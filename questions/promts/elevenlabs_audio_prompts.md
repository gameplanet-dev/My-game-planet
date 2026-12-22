# مطالبات توليد أصوات لعبة «صراع العباقرة» بواسطة ElevenLabs
# Clash of Geniuses - Complete ElevenLabs Audio Generation Prompts

جميع الأصوات الـ 13 المطلوبة للعبة، مع الأداة المناسبة في ElevenLabs، والمدة الدقيقة بالثواني، والمطالبات النصية الجاهزة للنسخ المباشر.

المسار النهائي لحفظ الملفات داخل المشروع:
`assets/audio/games/clash-of-geniuses/`
(وفي الحزمة: `C:\GamePlanetPackages\clash-of-geniuses\assets\audio\`)

---

## القسم الأول: المؤثرات الصوتية والموسيقى (Sound Effects - SFX)
يتم توليد هذه الملفات عبر أداة **ElevenLabs Sound Effects**:
- **الأداة**: Sound Effects Generator
- **Prompt Influence**: بين `0.3` و `0.5`
- **Output Format**: MP3 / WAV (يُحفظ بامتداد `.wav`)

---

### 1. الموسيقى التصويرية لخلفية الأسئلة
- **اسم الملف**: `bg_music.wav`
- **المدة المحددة**: `30` إلى `40` ثانية (Seamless Loop)
- **المطالبة (Prompt)**:
```text
Minimalist suspenseful game show background music loop, soft ambient synth pads, subtle ticking pulse, very quiet, low volume, non-intrusive, mysterious and focused quiz atmosphere, 110 bpm, seamless audio loop
```
- **الوصف**: موسيقى خلفية هادئة ومنخفضة الصوت للمسابقات الذهنية، لا تغطي على صوت قارئ الشاشة ولا تشتت ذهن الكفيف.

---

### 2. صوت ظهور السؤال وبداية الجولة
- **اسم الملف**: `round_start.wav`
- **المدة المحددة**: `1.5` إلى `2.0` ثانية
- **المطالبة (Prompt)**:
```text
Energetic modern game show round intro sound effect, crisp futuristic whoosh transition followed by an electronic chime bell, triumphant and clean, high quality
```
- **الوصف**: مؤثر انطلاق جولة جديدة وظهور نص السؤال على الشاشة.

---

### 3. صوت انتهاء وقت الجولة / انتهاء مهلة التفكير
- **اسم الملف**: `round_end.wav`
- **المدة المحددة**: `1.5` إلى `2.0` ثانية
- **المطالبة (Prompt)**:
```text
Television quiz show time-up gong, digital timer expiration chime, deep resonant bell with a soft reverb tail, decisive, round finished
```
- **الوصف**: صوت جونج تلفزيوني رنان يعلن انتهاء وقت السؤال وحسم الإجابات.

---

### 4. صوت نقر واختيار الإجابة
- **اسم الملف**: `answer_select.wav`
- **المدة المحددة**: `0.3` إلى `0.5` ثانية
- **المطالبة (Prompt)**:
```text
Clean snappy mobile UI button click, tactile tactile bubble pop with a slight glass chime undertone, satisfying interactive interface feedback sound
```
- **الوصف**: نقرة تفاعلية خاطفة ومريحة عند لمس واختيار أحد الخيارات الثلاثة.

---

### 5. صوت الإجابة الصحيحة (+1 نقطة)
- **اسم الملف**: `answer_correct.wav`
- **المدة المحددة**: `1.2` إلى `1.8` ثانية
- **المطالبة (Prompt)**:
```text
Bright joyful success chime, uplifting major chord sparkle, positive quiz win audio cue, video game reward sparkle, crisp and crystal clear
```
- **الوصف**: رنة نصر مشرقة ومبهجة عند تقييم الإجابة كصحيحة وكسب النقطة.

---

### 6. صوت الإجابة الخاطئة
- **اسم الملف**: `answer_wrong.wav`
- **المدة المحددة**: `1.0` إلى `1.5` ثانية
- **المطالبة (Prompt)**:
```text
Gentle descending error buzzer, soft muted fail tone, game show incorrect answer sound, distinct but not harsh or grating, accessibility friendly
```
- **الوصف**: نغمة خطأ هابطة وناعمة ومريحة للأذن ولا تزعج مستخدم قارئ الشاشة.

---

### 7. صوت تكتكة المؤقت التنازلي
- **اسم الملف**: `timer_tick.wav`
- **المدة المحددة**: `1.0` ثانية (تكة نقية تتكرر كل ثانية)
- **المطالبة (Prompt)**:
```text
Single crisp mechanical clock tick, high-precision watch movement pulse, woodblock metronome click, clean acoustic transient, isolated on black silence
```
- **الوصف**: نبضة ساعة ميكانيكية دقيقة تسمع كل ثانية بعد انتهاء فترة القراءة الأربع ثوانٍ.

---

### 8. صوت الإيقاف المؤقت للعبة
- **اسم الملف**: `cog_pause.wav`
- **المدة المحددة**: `0.8` إلى `1.2` ثانية
- **المطالبة (Prompt)**:
```text
Subtle retro tape stop sound effect, descending pitch electronic power-down beep, clean game pause interface audio
```
- **الوصف**: هبوط ترددي خفيف يعلن توقف مجريات المباراة مؤقتاً بأمر المالك.

---

### 9. صوت استئناف اللعبة
- **اسم الملف**: `cog_resume.wav`
- **المدة المحددة**: `0.8` إلى `1.2` ثانية
- **المطالبة (Prompt)**:
```text
Ascending two-tone melodic electronic chime, game resume audio notification, uplifting re-activation sound
```
- **الوصف**: نغمة صعود ثنائية تفاؤلية تؤكد استئناف المباراة وعودة المؤقت للعمل.

---

### 10. صوت إقصاء اللاعب من المباراة (عند وصول نقاطه إلى 0)
- **اسم الملف**: `player_eliminated.wav`
- **المدة المحددة**: `2.0` إلى `2.5` ثانية
- **المطالبة (Prompt)**:
```text
Dramatic game show player elimination sound effect, deep descending synthesizer impact with a heavy metallic boom, dark defeat resonance, echoing gong of disqualification, crisp and punchy
```
- **الوصف**: صوت إقصاء درامي وقوي يُسمع لجميع المتواجدين في الغرفة (اللاعبين والمتفرجين) عند وصول نقاط أي لاعب إلى صفر وخروجه من المنافسة.

---

## القسم الثاني: التنبيهات الصوتية الحماسية بالذكاء الاصطناعي "أسرع!" (TTS)
يتم توليد هذه الملفات عبر أداة **Text to Speech (TTS)**:
- **النموذج الموصى به**: `Eleven Multilingual v2` أو `Eleven Turbo v2.5`
- **Stability**: `0.55`
- **Clarity + Similarity**: `0.80`
- **Style Exaggeration**: `0.25`

تُسمع هذه التنبيهات تلقائياً عند بقاء **5 ثوانٍ فقط** قبل انتهاء مهلة السؤال، وتعمل بحسب لغة كل لاعب في هاتفه.

---

### 11. التنبيه العربي
- **اسم الملف**: `hurry_up_ar.wav`
- **المدة المستهدفة**: `1.0` إلى `1.2` ثانية
- **النص المشكول**:
```text
أَسْرِعْ!
```
- **ملاحظة الأداء**: نبرة صوتية حماسية ومحفزة لمقدم برامج مسابقات عربي واضح النطق.

---

### 12. التنبيه الإنجليزي
- **اسم الملف**: `hurry_up_en.wav`
- **المدة المستهدفة**: `0.8` إلى `1.0` ثانية
- **النص**:
```text
Hurry up!
```
- **ملاحظة الأداء**: نبرة سريعة ومشجعة واضحة النبر مثل أصوات (Adam أو Rachel أو George).

---

### 13. التنبيه الفرنسي
- **اسم الملف**: `hurry_up_fr.wav`
- **المدة المستهدفة**: `0.8` إلى `1.0` ثانية
- **النص**:
```text
Plus vite !
```
- **ملاحظة الأداء**: نبرة فرنسية حيوية تحث على الإسراع في الإجابة.

---

### 14. التنبيه الإسباني
- **اسم الملف**: `hurry_up_es.wav`
- **المدة المستهدفة**: `0.9` إلى `1.1` ثانية
- **النص**:
```text
¡Más rápido!
```
- **ملاحظة الأداء**: نبرة إسبانية / لاتينية دافئة ومحفزة.
