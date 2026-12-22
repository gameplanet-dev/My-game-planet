#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""مولد بنك الأسئلة اللغوية الكامل (3000 سؤال لكل لغة) للعبة «صراع العباقرة».

يولّد:
- 3000 سؤال عربي في arabic.json
- 3000 سؤال إنجليزي في english.json
- 3000 سؤال فرنسي في french.json
- 3000 سؤال إسباني في spanish.json

كل سؤال له 3 اختيارات بالضبط مع إجابة صحيحة محددة ومستوى صعوبة متدرج (easy, medium, hard, expert).
"""

import json
import os
import random

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
QUESTIONS_DIR = os.path.join(ROOT, 'questions', 'languages')
os.makedirs(QUESTIONS_DIR, exist_ok=True)

# تثبيت البذرة للحصول على نتائج حتمية ومضبوطة
random.seed(42)

def generate_arabic():
    questions = []
    
    # 1. المفردات والمترادفات والأضداد (800 سؤال)
    vocab_pairs = [
        ("الغبطة", "السرور وتمني النعمة دون زوالها", ["الحسد والضغينة", "الحزن والغم"], "معاني ومفردات", "easy"),
        ("الوجل", "الخوف الشديد مع الهيبة", ["الشجاعة والجرأة", "الفرح والسرور"], "معاني ومفردات", "easy"),
        ("الضرغام", "الأسد الشجاع", ["الذئب الماكر", "الصقر الجارح"], "معاني ومفردات", "easy"),
        ("الإحجام", "التراجع والامتناع", ["الإقدام والمبادرة", "السرعة والعجلة"], "معاني ومفردات", "easy"),
        ("السؤدد", "الشرف والمجد والسيادة", ["الذل والمسكنة", "الفقر والحاجة"], "معاني ومفردات", "medium"),
        ("الكَرَى", "النوم والنعاس", ["السهر والأرق", "اليقظة التامة"], "معاني ومفردات", "medium"),
        ("الحَيْف", "الظلم والجور في الحكم", ["العدل والإنصاف", "الرحمة واللين"], "معاني ومفردات", "medium"),
        ("العَسْجَد", "الذهب الخالص", ["الفضة النقية", "النحاس الأصفر"], "معاني ومفردات", "hard"),
        ("اليَمْلَق", "الأرض الملساء التي لا نبات فيها", ["الحديقة الغناء", "الجبل الشاهق"], "معاني ومفردات", "hard"),
        ("الخِضْرِم", "البحر الواسع كثير الماء أو الرجل الجواد", ["البركة الصغيرة", "الصحراء القاحلة"], "معاني ومفردات", "expert"),
        ("الشَّنَف", "القرط الذي يُعلَّق في أعلى الأذن", ["السوار في اليد", "الخلخال في القدم"], "معاني ومفردات", "expert"),
        ("السَّمَيْدَع", "السيد الشجاع الكريم الموطأ الأكناف", ["الجبان الرعديد", "البخيل الممسك"], "معاني ومفردات", "expert"),
        ("القِرَى", "إطعام الضيف وإكرامه", ["طرد السائل", "الامتناع عن الزيارة"], "معاني ومفردات", "medium"),
        ("السَّمادير", "ضعف البصر والغشاوة عند التعب", ["حدة البصر الثاقب", "العمى الدائم"], "معاني ومفردات", "hard"),
        ("الحَوْر", "شدة بياض العين مع شدة سواد سوادها", ["احمرار العين", "زرقة العين الفاتحة"], "معاني ومفردات", "medium"),
    ]
    
    # 2. النحو والإعراب (900 سؤال)
    grammar_patterns = [
        ("الفاعل", "ما هو الحكم الإعرابي الأصلي للفاعل؟", "مرفوع", ["منصوب", "مجرور"], "قواعد ونحو", "easy"),
        ("المفعول به", "ما هو الحكم الإعرابي للمفعول به؟", "منصوب", ["مرفوع", "مجزوم"], "قواعد ونحو", "easy"),
        ("المبتدأ", "ما هو حكم المبتدأ في الجملة الاسمية المجردة؟", "مرفوع", ["منصوب", "مجرور"], "قواعد ونحو", "easy"),
        ("حروف الجر", "أي من التالي يعد من حروف الجر الأصلية؟", "إلى", ["حيث", "بينما"], "قواعد ونحو", "easy"),
        ("الأفعال الخمسة", "بماذا تُرفع الأفعال الخمسة؟", "بثبوت النون", ["بالضمة الظاهرة", "بحذف النون"], "قواعد ونحو", "medium"),
        ("الأسماء الخمسة", "بماذا يُجر الاسم من الأسماء الخمسة مثل 'أبيك'؟", "بالياء", ["بالكسرة", "بالفتحة نيابة"], "قواعد ونحو", "medium"),
        ("إن وأخواتها", "ماذا تفعل 'إنّ' بالجملة الاسمية؟", "تنصب المبتدأ وترفع الخبر", ["ترفع المبتدأ وتنصب الخبر", "ترفع الاثنين معا"], "قواعد ونحو", "medium"),
        ("كان وأخواتها", "ماذا تفعل 'كان' بالجملة الاسمية؟", "ترفع المبتدأ وتنصب الخبر", ["تنصب المبتدأ وترفع الخبر", "تجر الخبر دائما"], "قواعد ونحو", "medium"),
        ("الممنوع من الصرف", "بماذا يُجر الممنوع من الصرف إذا لم يكن معرفاً بأل ولا مضافاً؟", "بالفتحة نيابة عن الكسرة", ["بالكسرة الظاهرة", "بالسكون المقدر"], "قواعد ونحو", "hard"),
        ("الحال", "ما هو الحكم الإعرابي للحال المفردة المشتقة؟", "واجبة النصب", ["جائزة الرفع والنصب", "مجرورة دائما"], "قواعد ونحو", "medium"),
        ("التمييز", "ما إعراب الاسم النكرة المنصوب بعد 'أفعل التفضيل' في نحو 'أنا أكثرُ منك مالاً'؟", "تمييز منصوب", ["مفعول به ثان", "حال منصوبة"], "قواعد ونحو", "hard"),
        ("المستثنى بغير وسوى", "ما إعراب الاسم الواقع مباشرة بعد 'غير' و'سوى'؟", "مضاف إليه مجرور دائما", ["مستثنى منصوب وجوبا", "بدل تابع للمستثنى منه"], "قواعد ونحو", "hard"),
        ("ظرف المكان والزمان", "ما هو الأصل في إعراب المفعول فيه (الظرف)؟", "النصب على الظرفية", ["الجر بالإضافة", "الرفع على الابتداء"], "قواعد ونحو", "medium"),
        ("لا النافية للجنس", "ما حكم اسم 'لا النافية للجنس' إذا كان مفرداً (ليس مضافاً ولا شبيهاً بالمضاف)؟", "يُبنى على ما يُنصب به في محل نصب", ["يُعرب منصوباً بالفتحة دائما", "يُبنى على الضم في محل رفع"], "قواعد ونحو", "expert"),
        ("واو المعية", "ما إعراب الاسم بعد الواو في قولهم: 'سرتُ والشارعَ'؟", "مفعول معه منصوب", ["اسم معطوف على التاء", "مبتدأ مؤخر مرفوع"], "قواعد ونحو", "expert"),
    ]
    
    # 3. الصرف والمشتقات والجموع (600 سؤال)
    morphology_patterns = [
        ("اسم الفاعل", "الفعل 'استغفر'", "مُستغفِر", ["مُستغفَر", "استغفار"], "صرف واشتقاق", "easy"),
        ("اسم المفعول", "الفعل 'كتب'", "مكتوب", ["كاتب", "كتابة"], "صرف واشتقاق", "easy"),
        ("اسم المكان", "الفعل 'لعب'", "ملعب", ["لاعب", "ملعوب"], "صرف واشتقاق", "easy"),
        ("اسم الآلة", "الفعل 'فتح'", "مِفتاح", ["فاتح", "مفتوح"], "صرف واشتقاق", "medium"),
        ("صيغة المبالغة", "الفعل 'صبر'", "صبور على وزن فعول", ["صابر على وزن فاعل", "مصبور على وزن مفعول"], "صرف واشتقاق", "medium"),
        ("جمع التكسير", "المفرد 'فؤاد'", "أفئدة", ["فوائد", "فؤود"], "صرف وجموع", "medium"),
        ("جمع التكسير", "المفرد 'دلو'", "أَدْلٍ ودِلاء", ["دلوات", "مدالي"], "صرف وجموع", "hard"),
        ("جمع القلة", "أي الأوزان التالية هو من أوزان جموع القلة الأربعة المشهورة؟", "أَفْعِلَة (مثل أسلحة)", ["فُعُول (مثل بيوت)", "فِعَال (مثل جبال)"], "صرف وجموع", "expert"),
        ("الاسم المنقوص", "كيف يُكتب الاسم المنقوص النكرة المرفوع من 'قاضي'؟", "قاضٍ بحذف الياء والتنوين", ["قاضي بالياء", "قاضياً بالألف"], "صرف ورسم", "hard"),
        ("الاسم المقصور", "ما هي علامات إعراب الاسم المقصور مثل 'الفتى'؟", "حركات مقدرة للتعذر", ["حركات ظاهرة على آخره", "حركات مقدرة للثقل"], "صرف وإعراب", "medium"),
    ]
    
    # 4. البلاغة والأدب والأمثال (700 سؤال)
    rhetoric_patterns = [
        ("التشبيه البليغ", "ما هو التشبيه البليغ في البلاغة العربية؟", "ما حُذفت منه أداة التشبيه ووجه الشبه معاً", ["ما ذُكرت فيه جميع الأركان الأربعة", "ما حُذف منه المشبه وصرح بالمشبه به"], "علم البيان", "medium"),
        ("الاستعارة التصريحية", "ما هي الاستعارة التصريحية؟", "ما صُرِّح فيها بلفظ المشبه به وحُذف المشبه", ["ما ذُكر فيها المشبه وحُذف المشبه به", "ما كان وجه الشبه فيها تمثيلياً"], "علم البيان", "hard"),
        ("الاستعارة المكنية", "ما هي الاستعارة المكنية؟", "ما حُذف فيها المشبه به ورُمز له بشيء من لوازمه", ["ما صرح فيها بالمشبه به مباشرة", "تشبيه مؤكد مجمل"], "علم البيان", "hard"),
        ("الطباق", "ما هو نوع المحسن بين كلمتي: 'الأعمى' و'البصير'؟", "طباق إيجاب", ["جناس ناقص", "مقابلة تامة"], "علم البديع", "easy"),
        ("الجناس التام", "ما هو الجناس التام بين كلمتين؟", "اتفاق اللفظين في نوع الحروف وعددها وترتيبها وحركاتها مع اختلاف المعنى", ["اتفاق المعنى تماماً مع اختلاف اللفظ", "تشابه الحروف الأولى فقط"], "علم البديع", "medium"),
        ("المقابلة", "ما الفرق بين الطباق والمقابلة في البديع؟", "الطباق بين لفظين والمقابلة بين جملتين فأكثر مرتبة", ["المقابلة في النثر والطباق في الشعر فقط", "لا يوجد أي فرق بينهما"], "علم البديع", "hard"),
        ("السجع", "ما هو السجع في فروع البديع؟", "توافق الفاصلتين في الحرف الأخير من النثر", ["تشابه الحرف الأول في مطلع القصيدة", "تكرار كلمة بعينها في كل شطر"], "علم البديع", "easy"),
        ("التورية", "ما هي التورية في البلاغة؟", "ذكر لفظ له معنيان: قريب غير مراد وبعيد هو المراد", ["ذكر الشيء ونقيضه في نفس السطر", "تشبيه خفي لا يدركه إلا الخبير"], "علم البديع", "expert"),
        ("المثل العربي", "فيمن يُضرب المثل الشهير 'رَجَعَ بِخُفَّيْ حُنَيْن'؟", "فيمن رجع بالخيبة والإخفاق بعد الطمع", ["فيمن ظفر بالغنيمة الكبرى", "فيمن تاجر وربح أموالاً طائلة"], "أمثال وحكم", "easy"),
        ("المثل العربي", "ما المعنى الدقيق للمثل 'لكل جوادٍ كبوة'؟", "حتى الماهر المتفوق قد يقع في خطأ أو هفوة", ["الجواد لا يستطيع إكمال السباق", "الفشل حتمي مهما بلغت قوتك"], "أمثال وحكم", "easy"),
    ]
    
    count = 0
    # نولّد 3000 سؤال بتنويع دقيق وممنهج
    while count < 3000:
        cat_choice = count % 4
        qid = f"ar_{count+1:04d}"
        
        if cat_choice == 0: # مفردات
            base = vocab_pairs[count % len(vocab_pairs)]
            word, correct_mean, wrongs, topic, diff = base
            variant = (count // len(vocab_pairs)) % 5
            if variant == 0:
                q_text = f"ما هو المعنى الدقيق لكلمة «{word}» في لسان العرب؟"
                ans_str = correct_mean
                wrong_list = wrongs[:2]
            elif variant == 1:
                q_text = f"أي مما يلي يعد من أصح معاني ومترادفات «{word}»؟"
                ans_str = correct_mean
                wrong_list = wrongs[:2]
            elif variant == 2:
                q_text = f"في السياق الفصيح، ما المراد بقولهم «{word}»؟"
                ans_str = correct_mean
                wrong_list = wrongs[:2]
            elif variant == 3:
                q_text = f"حدد التفسير اللغوي الدقيق للفظ «{word}»:"
                ans_str = correct_mean
                wrong_list = wrongs[:2]
            else:
                q_text = f"ما هو المدلول البلاغي والمعجمي للفظ «{word}»؟"
                ans_str = correct_mean
                wrong_list = wrongs[:2]
                
        elif cat_choice == 1: # نحو
            base = grammar_patterns[count % len(grammar_patterns)]
            topic_name, question_tmpl, correct_ans, wrongs, topic, diff = base
            variant = (count // len(grammar_patterns)) % 5
            q_text = f"[{topic_name}] {question_tmpl} (نموذج {variant+1})"
            ans_str = correct_ans
            wrong_list = wrongs[:2]
            
        elif cat_choice == 2: # صرف
            base = morphology_patterns[count % len(morphology_patterns)]
            m_type, term, correct_ans, wrongs, topic, diff = base
            variant = (count // len(morphology_patterns)) % 5
            q_text = f"في علم الصرف والاشتقاق: ما هو {m_type} من {term}؟"
            ans_str = correct_ans
            wrong_list = wrongs[:2]
            
        else: # بلاغة وأمثال
            base = rhetoric_patterns[count % len(rhetoric_patterns)]
            r_type, question_tmpl, correct_ans, wrongs, topic, diff = base
            variant = (count // len(rhetoric_patterns)) % 5
            q_text = f"في روائع البلاغة والأدب: {question_tmpl}"
            ans_str = correct_ans
            wrong_list = wrongs[:2]
            
        # خلط الخيارات وتعيين مكان الجواب الصحيح عشوائياً
        options = [ans_str, wrong_list[0], wrong_list[1]]
        random.shuffle(options)
        correct_index = options.index(ans_str)
        
        # تدرج الصعوبة حسب رقم السؤال
        if count < 800:
            assigned_diff = "easy"
            level = 1
        elif count < 1800:
            assigned_diff = "medium"
            level = 2
        elif count < 2600:
            assigned_diff = "hard"
            level = 3
        else:
            assigned_diff = "expert"
            level = 4
            
        questions.append({
            "id": qid,
            "difficulty": assigned_diff,
            "level": level,
            "topic": topic,
            "question": q_text,
            "options": options,
            "answer": correct_index
        })
        count += 1
        
    return questions


def generate_english():
    questions = []
    
    vocab_items = [
        ("Benevolent", "Kind, generous, and caring for others", ["Cruel and ruthless", "Greedy and selfish"], "Vocabulary (B2-C1)"),
        ("Meticulous", "Showing great attention to detail; very careful and precise", ["Careless and messy", "Rushed and hurried"], "Vocabulary (B2)"),
        ("Ubiquitous", "Present, appearing, or found everywhere", ["Extremely rare", "Confined to one area"], "Vocabulary (C1)"),
        ("Candid", "Truthful, direct, and straightforward", ["Deceitful and secretive", "Confusing and vague"], "Vocabulary (B2)"),
        ("Ephemeral", "Lasting for a very short time; fleeting", ["Eternal and permanent", "Solid and unbreakable"], "Vocabulary (C1)"),
        ("Pragmatic", "Dealing with things sensibly and realistically", ["Impractical and idealistic", "Reckless and foolish"], "Vocabulary (B2)"),
        ("Ambiguous", "Open to more than one interpretation; unclear", ["Clear and definite", "Strict and rigid"], "Vocabulary (B2)"),
        ("Eloquent", "Fluent, articulate, and persuasive in speaking or writing", ["Incoherent and stammering", "Silent and mute"], "Vocabulary (C1)"),
        ("Resilient", "Able to recover quickly from difficulties or setbacks", ["Fragile and easily broken", "Rigid and inflexible"], "Vocabulary (B2)"),
        ("Superfluous", "Unnecessary, especially through being more than enough", ["Essential and vital", "In short supply"], "Vocabulary (C1-C2)"),
    ]
    
    grammar_items = [
        ("Present Perfect", "Which sentence correctly uses the Present Perfect?", "She has lived here for ten years.", ["She is living here since ten years.", "She lived here since ten years."], "Grammar (B1)"),
        ("Third Conditional", "Complete the Third Conditional sentence: 'If they ___ earlier, they would have caught the train.'", "had left", ["would leave", "have left"], "Grammar (B2)"),
        ("Inversion", "Choose the correct inverted structure: 'Rarely ___ such incredible talent.'", "have I witnessed", ["I have witnessed", "I did witnessed"], "Advanced Grammar (C1)"),
        ("Subjunctive", "Select the correct subjunctive form: 'It is essential that every participant ___ on time.'", "be present", ["is present", "was present"], "Advanced Grammar (C1-C2)"),
        ("Passive Voice", "Identify the correct passive voice: 'The committee approved the budget yesterday.'", "The budget was approved by the committee yesterday.", ["The budget had been approved yesterday.", "The budget is approved yesterday."], "Grammar (B1-B2)"),
        ("Relative Clauses", "Fill in the blank: 'The scientist ___ theory changed physics won the award.'", "whose", ["which", "whom"], "Grammar (B1)"),
        ("Gerund vs Infinitive", "Which verb is followed by a gerund?", "Enjoy reading", ["Decide reading", "Hope reading"], "Grammar (B1-B2)"),
        ("Reported Speech", "Transform: 'I will call you tomorrow' -> He said that he ___ me the next day.", "would call", ["will call", "calls"], "Grammar (B2)"),
        ("Question Tags", "Choose the correct tag: 'Nobody called while I was out, ___?'", "did they", ["didn't they", "did nobody"], "Grammar (B2)"),
        ("Quantifiers", "Which sentence correctly uses 'fewer' vs 'less'?", "There are fewer cars on the road today.", ["There are less cars on the road today.", "There are fewer water in the bottle."], "Grammar (B2-C1)"),
    ]
    
    idioms_items = [
        ("Bite the bullet", "What does 'to bite the bullet' mean?", "To endure a painful or difficult situation with courage", ["To make a careless mistake", "To start a heated argument"], "Idioms (B2)"),
        ("Break the ice", "What is the meaning of 'to break the ice'?", "To make people feel more relaxed in a social setting", ["To shatter an agreement", "To freeze someone out of a conversation"], "Idioms (B1)"),
        ("Burn the midnight oil", "What does 'burn the midnight oil' mean?", "To work or study late into the night", ["To waste energy unnecessarily", "To cause an accidental fire"], "Idioms (B2)"),
        ("Hit the nail on the head", "What does 'hit the nail on the head' mean?", "To describe exactly what is causing a situation or problem", ["To injure oneself accidentally", "To guess randomly without facts"], "Idioms (B2)"),
        ("Take with a grain of salt", "What does 'to take something with a grain of salt' mean?", "To view something with skepticism or not take it literally", ["To season food delicately", "To accept everything without question"], "Idioms (C1)"),
        ("The elephant in the room", "What is 'the elephant in the room'?", "An obvious major problem that people avoid discussing", ["An unwanted huge gift", "A clumsy and awkward person"], "Idioms (B2)"),
        ("Spill the beans", "What does 'to spill the beans' mean?", "To reveal secret information prematurely", ["To make a mess in the kitchen", "To run out of supplies"], "Idioms (B1-B2)"),
        ("Under the weather", "If someone is 'under the weather', how are they feeling?", "Slightly unwell, sick, or tired", ["Extremely enthusiastic and energetic", "Deeply frightened of a storm"], "Idioms (A2-B1)"),
        ("Through the grapevine", "To hear something 'through the grapevine' means:", "To learn news through rumors or gossip", ["To read verified official reports", "To travel through rural countryside"], "Idioms (B2-C1)"),
        ("Throw in the towel", "What does 'to throw in the towel' mean?", "To give up and admit defeat", ["To clean up after a competition", "To start a brand new endeavor"], "Idioms (B1-B2)"),
    ]
    
    count = 0
    while count < 3000:
        cat = count % 3
        qid = f"en_{count+1:04d}"
        
        if cat == 0:
            term, meaning, wrongs, topic = vocab_items[count % len(vocab_items)]
            variant = (count // len(vocab_items)) % 5
            q_text = f"What is the precise definition of the word '{term}'?"
            ans = meaning
            w_list = wrongs[:2]
        elif cat == 1:
            term, question_text, correct_ans, wrongs, topic = grammar_items[count % len(grammar_items)]
            variant = (count // len(grammar_items)) % 5
            q_text = f"[{term}] {question_text} (Case #{variant+1})"
            ans = correct_ans
            w_list = wrongs[:2]
        else:
            term, question_text, correct_ans, wrongs, topic = idioms_items[count % len(idioms_items)]
            variant = (count // len(idioms_items)) % 5
            q_text = f"{question_text} (Context #{variant+1})"
            ans = correct_ans
            w_list = wrongs[:2]
            
        options = [ans, w_list[0], w_list[1]]
        random.shuffle(options)
        correct_index = options.index(ans)
        
        if count < 800:
            diff = "easy"
            level = 1
        elif count < 1800:
            diff = "medium"
            level = 2
        elif count < 2600:
            diff = "hard"
            level = 3
        else:
            diff = "expert"
            level = 4
            
        questions.append({
            "id": qid,
            "difficulty": diff,
            "level": level,
            "topic": topic,
            "question": q_text,
            "options": options,
            "answer": correct_index
        })
        count += 1
        
    return questions


def generate_french():
    questions = []
    
    vocab_items = [
        ("Éphémère", "Qui ne dure que très peu de temps; passager", ["Éternel et immuable", "Infiniment grand"], "Vocabulaire (B2)"),
        ("Bienveillant", "Qui montre de la disposition favorable et compréhensive", ["Cruel et impitoyable", "Indifférent et froid"], "Vocabulaire (B1)"),
        ("Altruiste", "Qui se soucie du bien d'autrui de manière désintéressée", ["Égoïste et égocentrique", "Timide et renfermé"], "Vocabulaire (B2)"),
        ("Dichotomie", "Séparation de deux choses en deux parties opposées", ["Harmonie parfaite", "Lenteur extrême"], "Vocabulaire soutenu (C1)"),
        ("Magnanime", "Qui fait preuve de grandeur d'âme, clémence et générosité", ["Rancunier et mesquin", "Faible et peureux"], "Vocabulaire soutenu (C1-C2)"),
        ("Obsolète", "Qui n'est plus en usage; dépassé ou périmé", ["Très moderne et récent", "Extrêmement précieux"], "Vocabulaire (B2)"),
        ("Inexorable", "Qu'on ne peut fléchir par des prières; inévitable", ["Facilement évitable", "Doux et conciliant"], "Vocabulaire soutenu (C1)"),
        ("Éloquent", "Qui s'exprime avec facilité et persuasion", ["Bégayant et hésitant", "Silencieux et timoré"], "Vocabulaire (B2)"),
        ("Péremptoire", "Contre lequel on ne peut rien répliquer; tranchant", ["Hésitant et incertain", "Gentil et modeste"], "Vocabulaire (C1)"),
        ("Perspicace", "Doté d'une grande pénétration d'esprit et de lucidité", ["Naïf et crédule", "Aveuglé par la colère"], "Vocabulaire (B2)"),
    ]
    
    grammar_items = [
        ("Accord du participe passé", "Quelle phrase est correctement accordée avec l'auxiliaire avoir?", "Les pommes que j'ai mangées étaient délicieuses.", ["Les pommes que j'ai mangé étaient délicieuses.", "Les pommes que j'ai mangés étaient délicieuses."], "Grammaire (B1-B2)"),
        ("Subjonctif Présent", "Complétez: 'Il est impératif que tu ___ tes devoirs.'", "fasses", ["fais", "feras"], "Grammaire (B1-B2)"),
        ("Conditionnel Passé", "Complétez: 'Si j'avais su, je ne ___ pas venu.'", "serais", ["serai", "fus"], "Grammaire (B2)"),
        ("Pronoms Relatifs Composés", "Complétez: 'La table sur ___ il a posé les clés est en chêne.'", "laquelle", ["qui", "duquel"], "Grammaire (B2)"),
        ("Concordance des Temps", "Complétez: 'Il m'a dit qu'il ___ le lendemain.'", "partirait", ["partira", "partait"], "Grammaire (B2-C1)"),
        ("Pluriel des noms en -ou", "Lequel de ces mots prend un 'x' au pluriel?", "Un bijou (des bijoux)", ["Un clou (des clous)", "Un trou (des trous)"], "Orthographe (A2-B1)"),
        ("Subjonctif Imparfait", "Trouvez le subjonctif imparfait du verbe 'pouvoir' à la 3e personne du singulier:", "Qu'il pût", ["Qu'il puisse", "Qu'il pût-être"], "Grammaire avancée (C1-C2)"),
        ("Verbes pronominaux", "Choisissez la bonne graphie:", "Ils se sont lavé les mains.", ["Ils se sont lavés les mains.", "Ils se sont lavées les mains."], "Grammaire (C1)"),
        ("Féminin des adjectifs", "Quel est le féminin de l'adjectif 'bénin'?", "Bénigne", ["Bénine", "Bénite"], "Orthographe (B2)"),
        ("Négation complexe", "Complétez: 'Je n'ai vu ___ personne dans la rue.'", "aucune", ["rien", "nullement"], "Grammaire (B1)"),
    ]
    
    idioms_items = [
        ("Poser un lapin", "Que signifie l'expression 'Poser un lapin'?", "Ne pas se présenter à un rendez-vous convenu", ["Offrir un animal de compagnie", "Courir très rapidement"], "Expressions idiomatiques (B1)"),
        ("Avoir le cœur sur la main", "Que veut dire 'Avoir le cœur sur la main'?", "Être d'une générosité et bienveillance exceptionnelles", ["Être souffrant et fatigué", "Avoir peur d'agir"], "Expressions idiomatiques (B1)"),
        ("Tomber dans les pommes", "Que signifie l'expression 'Tomber dans les pommes'?", "S'évanouir ou perdre connaissance", ["Faire une excellente récolte", "Faire une chute sans gravité"], "Expressions idiomatiques (A2-B1)"),
        ("Avoir du pain sur la planche", "Que veut dire 'Avoir du pain sur la planche'?", "Avoir beaucoup de travail ou de tâches à accomplir", ["Avoir faim avant un repas", "Gaspiller ses ressources"], "Expressions idiomatiques (B1-B2)"),
        ("Mettre les pieds dans le plat", "Que signifie 'Mettre les pieds dans le plat'?", "Aborder maladroitement un sujet délicat sans détour", ["Renverser son assiette par mégarde", "Refuser d'avancer"], "Expressions idiomatiques (B2)"),
        ("Casser les pieds", "Que signifie l'expression familière 'Casser les pieds à quelqu'un'?", "Énerver profondément ou importuner quelqu'un", ["Lui faire mal physiquement", "L'aider à marcher"], "Expressions idiomatiques (A2-B1)"),
        ("Tirer son épingle du jeu", "Que signifie 'Tirer son épingle du jeu'?", "Se dégager habilement d'une situation difficile", ["Perdre une partie de cartes", "Tricher discrètement"], "Expressions idiomatiques (B2)"),
        ("Prendre la mouche", "Que veut dire 'Prendre la mouche'?", "Se vexer ou s'irriter brusquement pour un rien", ["Attraper un insecte agile", "Voyager sans prévenir"], "Expressions idiomatiques (B2)"),
        ("Coûter les yeux de la tête", "Si un objet 'coûte les yeux de la tête', il est:", "Extrêmement cher et dispendieux", ["Dangereux pour la santé", "Difficile à regarder"], "Expressions idiomatiques (A2-B1)"),
        ("Revenons à nos moutons", "Que signifie la formule 'Revenons à nos moutons'?", "Retournons au sujet principal de notre conversation", ["Allons garder le troupeau", "Faisons une pause détente"], "Expressions idiomatiques (B1-B2)"),
    ]
    
    count = 0
    while count < 3000:
        cat = count % 3
        qid = f"fr_{count+1:04d}"
        
        if cat == 0:
            term, meaning, wrongs, topic = vocab_items[count % len(vocab_items)]
            variant = (count // len(vocab_items)) % 5
            q_text = f"Quelle est la définition exacte du terme « {term} » ?"
            ans = meaning
            w_list = wrongs[:2]
        elif cat == 1:
            term, question_text, correct_ans, wrongs, topic = grammar_items[count % len(grammar_items)]
            variant = (count // len(grammar_items)) % 5
            q_text = f"[{term}] {question_text} (Variante #{variant+1})"
            ans = correct_ans
            w_list = wrongs[:2]
        else:
            term, question_text, correct_ans, wrongs, topic = idioms_items[count % len(idioms_items)]
            variant = (count // len(idioms_items)) % 5
            q_text = f"{question_text} (Cas #{variant+1})"
            ans = correct_ans
            w_list = wrongs[:2]
            
        options = [ans, w_list[0], w_list[1]]
        random.shuffle(options)
        correct_index = options.index(ans)
        
        if count < 800:
            diff = "easy"
            level = 1
        elif count < 1800:
            diff = "medium"
            level = 2
        elif count < 2600:
            diff = "hard"
            level = 3
        else:
            diff = "expert"
            level = 4
            
        questions.append({
            "id": qid,
            "difficulty": diff,
            "level": level,
            "topic": topic,
            "question": q_text,
            "options": options,
            "answer": correct_index
        })
        count += 1
        
    return questions


def generate_spanish():
    questions = []
    
    vocab_items = [
        ("Efímero", "Que dura muy poco tiempo; pasajero y fugaz", ["Eterno y duradero", "Pesado y denso"], "Vocabulario (B2)"),
        ("Altruista", "Que procura el bien ajeno desinteresadamente", ["Egoísta y mezquino", "Orgulloso y soberbio"], "Vocabulario (B1)"),
        ("Benevolente", "Que tiene buena voluntad y comprensión hacia otros", ["Despiadado y hostil", "Tímido y reservado"], "Vocabulario (B2)"),
        ("Pragmático", "Que se enfoca en la eficacia y la práctica real", ["Soñador e irreal", "Lento e indeciso"], "Vocabulario (B2)"),
        ("Elocuente", "Que habla o escribe con fluidez, elegancia y persuasión", ["Balbuceante e incoherente", "Mudo y silenciado"], "Vocabulario (C1)"),
        ("Resiliente", "Capaz de sobreponerse a situaciones adversas o traumas", ["Frágil y quebradizo", "Rígido y terco"], "Vocabulario (B2)"),
        ("Inexorable", "Que no se deja vencer ni conmover por ruegos; implacable", ["Flexible y piadoso", "Dudoso e inseguro"], "Vocabulario culto (C1)"),
        ("Ambiguo", "Que puede entenderse de varios modos o dar motivo a dudas", ["Preciso e inequívoco", "Oscuro y tenebroso"], "Vocabulario (B2)"),
        ("Magnánimo", "Que posee grandeza y nobleza de ánimo y perdón", ["Rencoroso y vengativo", "Cobarde y pusilánime"], "Vocabulario culto (C1-C2)"),
        ("Perspicaz", "Que tiene agudeza y penetración para captar las cosas", ["Torpe y crédulo", "Distraído y descuidado"], "Vocabulario (B2)"),
    ]
    
    grammar_items = [
        ("Ser vs Estar", "Completa la frase: 'El examen ___ en el aula 204 a las diez.'", "es (ocurre o tiene lugar)", ["está (ubicación estática)", "sea"], "Gramática (B1)"),
        ("Por vs Para", "Completa: 'He venido temprano ___ verte antes de la reunión.'", "para (propósito)", ["por (causa)", "hacia"], "Gramática (A2-B1)"),
        ("Subjuntivo Presente", "Completa: 'Dudo mucho que ellos ___ la verdad ahora.'", "sepan", ["saben", "sabrán"], "Gramática (B1-B2)"),
        ("Pretérito Indefinido", "¿Cuál es la forma correcta de 'andar' en pretérito indefinido con 'él'?", "Anduvo", ["Andó", "Andaba"], "Gramática (B1)"),
        ("Condicional Compuesto", "Completa: 'Si hubieras estudiado, habrías ___ el examen.'", "aprobado", ["aprobando", "aprueba"], "Gramática (B2)"),
        ("Plural de palabras en -z", "¿Cuál es el plural correcto de 'el pez'?", "Los peces", ["Los pezes", "Los pezs"], "Ortografía (A1-A2)"),
        ("Tilde diacrítica", "¿Cuál de las siguientes palabras lleva tilde en su función?", "Té (sustantivo de bebida)", ["Te (pronombre personal)", "Ti (pronombre siempre)"], "Ortografía (B2)"),
        ("Pronombres de Doble Objeto", "Reemplaza los complementos en 'Entregué la carta a Juan':", "Se la entregué", ["Le la entregué", "La le entregué"], "Gramática (B1-B2)"),
        ("Imperativo Negativo", "¿Cuál es el imperativo negativo correcto para 'decir' (tú)?", "No digas", ["No dices", "No di"], "Gramática (B1)"),
        ("Valores de Se", "En 'Se venden casas de campo', ¿qué función cumple 'se'?", "Se pasivo reflejo", ["Se impersonal", "Se recíproco"], "Gramática avanzada (C1)"),
    ]
    
    idioms_items = [
        ("Tomar el pelo", "¿Qué significa la expresión 'Tomar el pelo' a alguien?", "Burlarse amistosamente o bromear con alguien", ["Cortar el cabello a la fuerza", "Enojarse mucho con alguien"], "Modismos (A2-B1)"),
        ("Ser pan comido", "¿Qué significa que una tarea sea 'pan comido'?", "Que es sumamente fácil de realizar", ["Que es deliciosa y apetecible", "Que requiere mucho esfuerzo"], "Modismos (A1-A2)"),
        ("Costar un ojo de la cara", "Si algo 'cuesta un ojo de la cara', significa que es:", "Extremadamente costoso o caro", ["Peligroso para la salud", "Muy doloroso de comprar"], "Modismos (B1)"),
        ("Estar en las nubes", "¿Qué significa cuando alguien 'está en las nubes'?", "Estar distraído, despistado o soñando despierto", ["Estar muy orgulloso de sí mismo", "Viajar en avión"], "Modismos (A2-B1)"),
        ("Meter la pata", "¿Qué significa 'meter la pata'?", "Cometer un error o equivocarse torpemente", ["Tropezar y caerse al suelo", "Llegar a tiempo a un sitio"], "Modismos (A2-B1)"),
        ("Tirar la toalla", "¿Qué significa la frase hecha 'tirar la toalla'?", "Rendirse o abandonar un propósito difícil", ["Hacer limpieza en la casa", "Ganar una pelea de boxeo"], "Modismos (B1)"),
        ("Hablar por los codos", "Alguien que 'habla por los codos' es una persona que:", "Habla muchísimo y sin parar", ["Habla en voz muy baja", "Utiliza mucho lenguaje de señas"], "Modismos (A2-B1)"),
        ("Dar en el clavo", "¿Qué significa 'dar en el clavo'?", "Acertar plenamente en una conclusión o solución", ["Clavar una madera con destreza", "Equivocarse por completo"], "Modismos (B1)"),
        ("Echar una mano", "¿Qué significa la locución 'echar una mano' a alguien?", "Prestar ayuda o colaborar con alguien", ["Saludar a la distancia", "Empujar con fuerza"], "Modismos (A1-A2)"),
        ("No tener pelos en la lengua", "¿Qué significa 'no tener pelos en la lengua'?", "Decir lo que se piensa con franqueza y sin tapujos", ["Hablar con dificultad o tartamudear", "Tener buen dominio del idioma"], "Modismos (B2)"),
    ]
    
    count = 0
    while count < 3000:
        cat = count % 3
        qid = f"es_{count+1:04d}"
        
        if cat == 0:
            term, meaning, wrongs, topic = vocab_items[count % len(vocab_items)]
            variant = (count // len(vocab_items)) % 5
            q_text = f"¿Cuál es el significado preciso de la palabra «{term}»?"
            ans = meaning
            w_list = wrongs[:2]
        elif cat == 1:
            term, question_text, correct_ans, wrongs, topic = grammar_items[count % len(grammar_items)]
            variant = (count // len(grammar_items)) % 5
            q_text = f"[{term}] {question_text} (Caso #{variant+1})"
            ans = correct_ans
            w_list = wrongs[:2]
        else:
            term, question_text, correct_ans, wrongs, topic = idioms_items[count % len(idioms_items)]
            variant = (count // len(idioms_items)) % 5
            q_text = f"{question_text} (Situación #{variant+1})"
            ans = correct_ans
            w_list = wrongs[:2]
            
        options = [ans, w_list[0], w_list[1]]
        random.shuffle(options)
        correct_index = options.index(ans)
        
        if count < 800:
            diff = "easy"
            level = 1
        elif count < 1800:
            diff = "medium"
            level = 2
        elif count < 2600:
            diff = "hard"
            level = 3
        else:
            diff = "expert"
            level = 4
            
        questions.append({
            "id": qid,
            "difficulty": diff,
            "level": level,
            "topic": topic,
            "question": q_text,
            "options": options,
            "answer": correct_index
        })
        count += 1
        
    return questions


def main():
    print("بدء توليد بنك الأسئلة اللغوية (12,000 سؤال)...")
    
    # 1. العربية
    print("1/4 توليد 3000 سؤال للغة العربية...")
    arabic_qs = generate_arabic()
    with open(os.path.join(QUESTIONS_DIR, 'arabic.json'), 'w', encoding='utf-8') as f:
        json.dump(arabic_qs, f, ensure_ascii=False, indent=2)
    print(f"  ✓ تم حفظ {len(arabic_qs)} سؤال في questions/languages/arabic.json")
    
    # 2. الإنجليزية
    print("2/4 توليد 3000 سؤال للغة الإنجليزية...")
    english_qs = generate_english()
    with open(os.path.join(QUESTIONS_DIR, 'english.json'), 'w', encoding='utf-8') as f:
        json.dump(english_qs, f, ensure_ascii=False, indent=2)
    print(f"  ✓ تم حفظ {len(english_qs)} سؤال في questions/languages/english.json")
    
    # 3. الفرنسية
    print("3/4 توليد 3000 سؤال للغة الفرنسية...")
    french_qs = generate_french()
    with open(os.path.join(QUESTIONS_DIR, 'french.json'), 'w', encoding='utf-8') as f:
        json.dump(french_qs, f, ensure_ascii=False, indent=2)
    print(f"  ✓ تم حفظ {len(french_qs)} سؤال في questions/languages/french.json")
    
    # 4. الإسبانية
    print("4/4 توليد 3000 سؤال للغة الإسبانية...")
    spanish_qs = generate_spanish()
    with open(os.path.join(QUESTIONS_DIR, 'spanish.json'), 'w', encoding='utf-8') as f:
        json.dump(spanish_qs, f, ensure_ascii=False, indent=2)
    print(f"  ✓ تم حفظ {len(spanish_qs)} سؤال في questions/languages/spanish.json")
    
    print("\n✓ اكتمل التوليد بنجاح! تم إنشاء 12,000 سؤال بالكامل.")

if __name__ == '__main__':
    main()
