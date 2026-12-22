# حزمة مطالبات الأصوات بالذكاء الاصطناعي لجزيرة الظلام (`assets/voice_prompts/`)

هذا المجلد مخصّص لتوليد أصوات **المعلّق البشري (ElevenLabs)** للعبة **جزيرة الظلام** باللغات الأربع (`ar`، `en`، `fr`، `es`) محلياً عبر وكيل ذكاء اصطناعي يمتلك مفتاحك:

* **المطالبة الشاملة الكاملة (للنسخ أو الإعطاء مباشرةً للوكيل المحلي):**
  `assets/voice_prompts/DARK_ISLAND_VOICE_PROMPTS_MASTER.md`
* **الملف البرمجي المنظم JSON لجميع المقاطع الـ 199 (796 ملف صوتي):**
  `assets/voice_prompts/dark_island_cues_manifest.json`

---

## مطالبة جاهزة قصيرة ترسلها للوكيل المحلي مباشرة

> افتح واقرأ الملف `assets/voice_prompts/DARK_ISLAND_VOICE_PROMPTS_MASTER.md` والملف `assets/voice_prompts/dark_island_cues_manifest.json` داخل هذا المشروع، ونفّذ جميع الخطوات المذكورة فيهما بالكامل من البداية حتى النهاية: اختَر أفضل الأصوات المناسبة لكل لغة واختبر عيّنات أولية للتركيب والنطق العربي والتشكيل، ثم ولّد جميع المقاطع الصوتية الـ 796 (199 مقطعاً × 4 لغات) بمفتاح ElevenLabs المحلي الخاص بي، ثم عالجها ونقّها وضغطها بـ `ffmpeg` (`-20 LUFS`، إزالة الصمت الزائد، Mono 24kHz MP3 بمعدل بت مضغوط `32k–40k` للحفاظ على خفة حجم الـ APK)، ثم افحص سلامة كل الملفات عبر `ffprobe` وشغّل جميع اختبارات المشروع (`generate_dark_island_voices.py --dry-run`، `check_orphan_audio_assets.mjs`، `falsify_orphan_audio_assets.mjs`، `dark_island_start_noise_check.dart`، `check_all_strings_covered.py`، `flutter analyze`، و`flutter test`) وأعِد بناء ملف الإصدار `build/app/outputs/flutter-apk/app-release.apk` وفي النهاية أعطني تقريراً بالنتيجة والحجم الإجمالي للأصوات والـ APK.
