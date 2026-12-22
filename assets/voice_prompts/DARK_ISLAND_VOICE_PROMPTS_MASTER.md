# MASTER PROMPT — Dark Island (جزيرة الظلام) ElevenLabs AI Voice Pack Generation, Audio Mastering, Compression & Release Verification

> **For the Local AI Agent:** You are operating inside the **GamePlanet** repository root. The user has authorized you to use their local **ElevenLabs API key** to synthesize, master, compress, validate, and bundle the complete **Dark Island** AI commentator voice pack across **4 languages (`ar`, `en`, `fr`, `es`)**, then verify all project contracts and rebuild the final Android release APK.
>
> Execute everything end-to-end autonomously without cutting corners. Only stop to ask the user if an external dependency (`ELEVENLABS_API_KEY`, `ffmpeg`, or quota/credit exhaustion) blocks progress.

---

## 1. Non-Negotiable Architecture & Scope Boundaries

1. **Dark Island ONLY:**
   - This voice system applies exclusively to **Dark Island (`جزيرة الظلام`)**. Do NOT modify Goalball, 99, Rock Paper Scissors, or Clash of Geniuses audio or announcements.
2. **Screen Reader OFF Only (Already Wired in Flutter):**
   - Runtime playback is ALREADY implemented in:
     - `lib/src/features/games/imported/dark-island/dark_island_voice_pack.dart`
     - `lib/src/features/games/imported/dark-island/game_panel_audio.dart`
     - `lib/src/features/games/imported/dark-island/game_panel.dart`
     - `lib/src/core/audio/audio_feedback_service.dart` (`playImportedGameVoiceSequence`)
   - When TalkBack / VoiceOver IS enabled (`SemanticsBinding.instance.semanticsEnabled == true`), Dark Island uses normal text announcements with full player usernames.
   - When Screen Reader is **OFF** (`!SemanticsBinding.instance.semanticsEnabled && spokenGameAnnouncements`), Dark Island plays your bundled `.mp3` clips sequentially (ducking ambient forest/rain sounds cleanly and restoring them afterward), falling back to `FlutterTts` only if a clip is missing.
   - **DO NOT** weaken Screen Reader behavior or remove usernames from text keys.
3. **Anonymous Role-Based Sports/Broadcast Commentary Style:**
   - Like *eFootball* / *EA FC Mobile* / AAA survival broadcasters, NEVER include arbitrary usernames or user IDs in AI audio. Always address roles (**«الحارس / الحارسة»** and **«الهارب / الهاربون»**, Guardian / Runner) with lively, vivid, urgent human energy.
4. **Strict Output Locations & File Naming Contract:**
   - Every generated audio clip MUST be saved to:
     - `assets/audio/games/dark-island/voices/ar/di_voice_<cue_id>.mp3`
     - `assets/audio/games/dark-island/voices/en/di_voice_<cue_id>.mp3`
     - `assets/audio/games/dark-island/voices/fr/di_voice_<cue_id>.mp3`
     - `assets/audio/games/dark-island/voices/es/di_voice_<cue_id>.mp3`
   - Exact count: **199 cues × 4 languages = 796 MP3 files**.
   - **CRITICAL:** Never remove the `di_voice_` filename prefix (`>= 6` characters required by `tool/check_orphan_audio_assets.mjs`), and NEVER put test `.mp3` or `.wav` scratch files inside `assets/audio/` — keep scratch/raw temp downloads in your OS temp directory or outside `assets/`, otherwise `check_orphan_audio_assets.mjs` will fail!
   - Already declared in `pubspec.yaml`:
     ```yaml
     - assets/audio/games/dark-island/voices/ar/
     - assets/audio/games/dark-island/voices/en/
     - assets/audio/games/dark-island/voices/fr/
     - assets/audio/games/dark-island/voices/es/
     ```

---

## 2. Existing Repository Tools & Machine-Readable Manifest

- **Machine-Readable JSON Manifest (same folder):** `assets/voice_prompts/dark_island_cues_manifest.json`
  - Contains all **199** cues, stitching roles, tone directions, `voice_settings`, and localized text for `ar`, `en`, `fr`, `es`.
- **Existing Baseline Batch Script:** `tool/generate_dark_island_voices.py`
  - Already parses `dark_island_voice_pack.dart` (`extract_cues_from_dart()`) to prove **100% cue parity** (`--dry-run`).
  - You may upgrade/extend `tool/generate_dark_island_voices.py` (for example: exponential backoff retries on HTTP 429/5xx, voice casting per language, custom per-cue `stability`/`style`, Arabic vocalization overrides for isolated numbers, stronger APK compression profile, and `ffprobe` validation) OR run a new helper script cleanly — as long as `python tool/generate_dark_island_voices.py --dry-run` keeps passing with zero errors!

---

## 3. End-to-End Execution Pipeline (Follow in Order)

### Step 1 — Preflight Checks
1. Inspect available tools:
   - `python --version`
   - `ffmpeg -version` & `ffprobe -version` (MUST be installed for compression, silence trim, LUFS loudness normalization, and audio validation!)
   - `node --version`
   - `flutter --version`
   - Check ElevenLabs credentials (`ELEVENLABS_API_KEY` environment variable or user-provided key; test `GET https://api.elevenlabs.io/v1/user/subscription` first to check remaining character quota vs estimated **~25,000–35,000 characters total** across all 796 clips!).
2. Run baseline parity check:
   ```bash
   python tool/generate_dark_island_voices.py --dry-run
   ```

### Step 2 — Voice Casting & Mandatory Pilot Audition (DO THIS BEFORE GENERATING ALL 796 CLIPS)
Before spending quota on all 796 clips:
1. Inspect available voices via `GET https://api.elevenlabs.io/v1/voices` (including user's library / cloned / curated voices) and pick the **best crisp dramatic narrator voice per language** (`ar`, `en`, `fr`, `es`) matching `eleven_multilingual_v2` (or language-native voice where stronger).
   - **Consistency Rule:** Within any single language (`ar` alone, `en` alone, `fr` alone, `es` alone), **EVERY ONE of the 199 cues MUST use the exact SAME speaker Voice ID** so concatenated sentences never switch speakers mid-sentence!
   - Prefer warm, authoritative, high-clarity male or female game-announcer / sports-broadcaster timbre without excessive breathy whisper or reverb tail.
2. Synthesize **only 8 pilot clips** per language first:
   - `mode_attack` (dramatic action)
   - `engage_start_runner` (urgent high-intensity alert)
   - `prox_approach_5` (critical danger)
   - `match_won_runners` (celebratory finale)
   - `plane_jumped_self` (stitching prefix)
   - `region_west` (stitching region)
   - `num_15` (stitching mid-sentence number)
   - `unit_meters` (stitching unit suffix)
3. **Concatenate and audit** `[plane_jumped_self, region_west, num_15, unit_meters]` (and `[unit_radar_guardian_is_in, region_west, num_15, unit_meters]`) using `ffmpeg`/`ffprobe` or direct listening if available:
   - Verify Arabic pronunciation is crisp and grammatical (*fusha* broadcast standard, no garbled endings).
   - Verify isolated numbers (`0`, `1`, `2`, `10`, `15`, `60`) do NOT have awkward pitch drops or trailing sighs.

### Step 3 — Pronunciation, Tashkeel (Arabic Diacritics) & Isolated Numbers Strategy
Pay special attention to TTS clarity:
1. **Isolated Digits (`num_0`..`num_60`)**:
   - Raw ASCII digits like `"1"`, `"2"`, `"5"` in ElevenLabs sometimes produce abrupt or inconsistent inflection when synthesized alone.
   - Check pilot output for `0`, `1`, `2`, `5`, `12`, `25`, `60`. If any language renders raw ASCII digits unnaturally:
     - Feed spelled-out clean words at synthesis time (saving strictly as `di_voice_num_<N>.mp3`):
       - **Arabic (`ar`):** e.g., `صِفْر`, `وَاحِد`, `اِثْنَان`, `ثَلَاثَة`, `أَرْبَعَة`, `خَمْسَة`, ... `سِتُّونَ` (clean Modern Standard Arabic neutral counting form, NOT shouting).
       - **English (`en`):** `"zero"`, `"one"`, `"two"`, ... `"sixty"`.
       - **French (`fr`):** `"zéro"`, `"un"`, `"deux"`, ... `"soixante"`.
       - **Spanish (`es`):** `"cero"`, `"uno"`, `"dos"`, ... `"sesenta"`.
   - Keep `voice_settings` for `num_*`, `region_*`, `unit_*`, `reward_*`, and stitching prefixes slightly tighter (`stability: 0.65`, `style: 0.18`, `similarity_boost: 0.78`, `use_speaker_boost: true`) so all fragments blend smoothly into one natural sentence!
2. **Arabic Vocalization (*Tashkeel*) Guardrails**:
   - In `eleven_multilingual_v2`, light tactical diacritics vastly improve accuracy on tricky Dark Island words (`حَارِسَة`, `هَارِب`, `مُشْتَبِك`, `مُتَبَقٍّ`, `انْفَكَّ`, `تَقَهْقُر`, `دَفَعْتَ`, `رُصِدَ`, `صُنْدُوق الإِمْدَاد`, `سُلِبَتْ / هُزِمَتْ`). Add clarifying harakat on ambiguous syllables if any pilot or audit sounds off.
   - Notice standalone suffixes/prefixes like `plane_jumped_self` (*"قفزة موفقة! هبطت الآن مع لحظتين محميتين في"*) and `phase_new_guardian` (*"تنطلق الآن بحارسة جديدة وأقوى!"*) flow directly into/from neighbor clips: end/start punctuation cleanly so ElevenLabs delivers natural rising/continuing intonation rather than a sleepy full stop mid-phrase!

### Step 4 — Runtime Audio Stitching Matrix (Know How Clips Combine Live)
At runtime, `AudioFeedbackService.playImportedGameVoiceSequence` plays queued `.mp3` clips sequentially back-to-back. Every stitching clip below MUST flow cleanly with zero big dead gaps:

1. **Position Update (`_announceSnapshot` / `moved` / `region_changed`):**
   - `[region_<dir>, num_<D>, unit_meters]`
   - Example: `"المنطقة الغربية" + "15" + "متر"` / `"West Zone" + "15" + "meters"`
2. **Runner Landed (`runner_jumped` self):**
   - `['plane_jumped_self', region_<dir>, num_<D>, 'unit_meters']`
3. **Plane Drop Countdown (`_syncPlaneDropCountdown`):**
   - `[num_<secondsLeft>, 'unit_jump_seconds_left']`
4. **Phase Started (`phase_started`):**
   - `['unit_phase_prefix', num_<phase>, 'phase_new_guardian']`
5. **Guardian Hit Remaining (`guardian_damaged`):**
   - `[num_<remaining>, 'unit_strikes_left_guardian']`
6. **Runner Struck Remaining (`runner_struck_by_guardian` self):**
   - `['guardian_attack_hit_self', num_<remaining>, 'unit_strikes_left_self']`
7. **Radar: Guardian Query (`guardian_query_result`):**
   - `['unit_radar_guardian_is_in', region_<dir>, num_<D>, 'unit_meters']`
8. **Radar: Runners Query (`runners_query_result`):**
   - Repeating for each runner: `['unit_radar_runner_in', region_<dir>, num_<D>, 'unit_meters', ...]`
9. **Active Effect Remaining Time (`effect_time_result`):**
   - Either `[num_<min>, 'unit_minutes_left', num_<sec>, 'unit_seconds_left']` OR `[num_<sec>, 'unit_seconds_left']`
10. **Airdrop Spawned (`airdrop_spawned`):**
    - `['airdrop_spawned', region_<dir>]`
4b. **Attack Cooldown Dynamic Seconds (`one_attack_locked` > 2s):**
    - `[num_<seconds>, 'unit_attack_wait_seconds']`
6b. **Runner Engagement Strike (`runner_struck`):**
    - Self: `['unit_strike_num_prefix', num_<strike>, 'runner_struck_self_next']`
    - Others: `['runner_struck_other_prefix', num_<strike>]`
11. **Airdrop Claimed (`airdrop_claimed`):**
    - `['airdrop_claimed_runner' | 'airdrop_claimed_guardian', 'reward_<type>']`
12. **Double-Tap Live Status Summary (`cuesForStatusSummary`):**
    - `['unit_phase_prefix', num_<phase>, 'mode_defense'|'mode_attack', region_<dir>, num_<D>, 'unit_meters', 'turn_forward'|'turn_backward', num_<gHP>, 'unit_strikes_left_guardian', (num_<rHP>, 'unit_strikes_left_self'), ('status_effect_speed'), ('status_effect_invis'), ('airdrop_near_hint')]`

---

## 5. Audio Mastering, Loudness Normalization & Compression Pipeline (CRITICAL)

GamePlanet's current APK already ships ~54 MB of game audio (~133.8 MB APK total). Adding 796 uncompressed MP3s carelessly could balloon the APK by +25–40 MB. You MUST apply **aggressive yet broadcast-clean speech compression and loudness normalization** with `ffmpeg`:

1. **ElevenLabs Request Format:**
   - Download intermediate raw MP3 at crisp quality (e.g. `mp3_44100_128` or `mp3_22050_32` — actually requesting `mp3_44100_128` or PCM/high-quality source before local `ffmpeg` downsampling + normalization avoids double-compression artifacts!). Wait: verify what formats your account tier supports (`mp3_44100_128` is standard Creator+, `mp3_22050_32` works on free/starter; adapt cleanly if API returns tier restriction!).
2. **Mandatory `ffmpeg` Mastering Chain (run on every raw clip to temp, then save final `.mp3`):**
   - **Leading/Trailing Silence Removal** (crucial so stitched clips flow seamlessly AND don't waste bytes on dead air):
     - `silenceremove=start_periods=1:start_threshold=-45dB:stop_periods=-1:stop_threshold=-45dB:stop_duration=0.04`
     - Notice for `fragment` / `prefix` / `suffix` clips, keeping `stop_duration=0.03` makes stitched transitions even tighter!
   - **Loudness Normalization** (matches Dark Island ambience ducking cleanly):
     - `loudnorm=I=-20:TP=-1.5:LRA=7`
   - **Tiny Safety Edge Fade** (prevents boundary pops/clicks when concatenated):
     - Optional gentle `afade=t=in:st=0:d=0.004` + fade-out ~5ms on tail.
   - **Optimal Speech Compression (Android-friendly, tiny footprint):**
     - Channels: **Mono** (`-ac 1`)
     - Sample rate: **`24000 Hz`** (`-ar 24000`)
     - Bitrate: **`-c:a libmp3lame -b:a 32k`** (or `-b:a 40k` / `-q:a 7` VBR — test 32k vs 40k on an Arabic sibilant clip like `attack_available` / `prox_approach_5`; 32k–40k mono @ 24kHz is ultra-crisp for mobile speech and keeps **all 796 clips combined around ~5–9 MB total!**).
     - Strip any unnecessary ID3 metadata/artwork overhead (`-map_metadata -1 -id3v2_version 0`) so small `num_*` clips don't waste 1 KB headers each!
   - Example single-clip `ffmpeg` command:
     ```bash
     ffmpeg -y -loglevel error -i raw_clip.mp3        -af "silenceremove=start_periods=1:start_threshold=-45dB:stop_periods=-1:stop_threshold=-45dB:stop_duration=0.04,loudnorm=I=-20:TP=-1.5:LRA=7"        -map_metadata -1 -id3v2_version 0 -ac 1 -ar 24000 -c:a libmp3lame -b:a 36k final_clip.mp3
     ```
     *(If `-b:a 36k` isn't accepted by a build of `libmp3lame`, use standard CBR `-b:a 32k` or `-b:a 40k`, or VBR `-q:a 7`.)*
3. **Target Budget & Size Audit:**
   - Measure total disk usage of `assets/audio/games/dark-island/voices/` across all 4 languages.
   - Target total footprint: **under 12 MB** (ideally **5–9 MB** for all 796 files combined). If over 12 MB, verify silence trimming & bitrate (`32k` mono `24kHz`, no padded metadata).

---

## 6. Post-Generation Quality Control, Contract Tests & Release APK Build

After generating and compressing all **796** files, execute EVERY check below and fix any issue before finishing:

1. **796-File Integrity & Audio Validation Script (Python + `ffprobe` / `ffmpeg`):**
   - Assert exact file count: `199` `.mp3` files in each of `ar`, `en`, `fr`, `es` (`796` total), matching every `cue_id` in `assets/voice_prompts/dark_island_cues_manifest.json`.
   - Assert NO file has size `< 500` bytes.
   - Run `ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1` on every clip: assert duration is valid (`0.15s <= dur <= 18.0s`).
   - Spot/bulk verify RMS / max volume with `ffmpeg -af volumedetect -f null -`: assert no silent/dead clips (`max_volume > -35 dB`) and no digital clipping (`max_volume <= -0.5 dB`).
   - Concatenate a few multi-cue samples into a temporary `/tmp` MP3 (`plane_jumped_self + region_west + num_15 + unit_meters` in `ar` and `en`) and inspect duration/waveform continuity.
2. **Project Contract & Safety Checks (ALL MUST EXIT 0):**
   ```bash
   python tool/generate_dark_island_voices.py --dry-run
   node tool/check_orphan_audio_assets.mjs
   node tool/falsify_orphan_audio_assets.mjs
   dart run tool/dark_island_start_noise_check.dart
   python tool/check_all_strings_covered.py
   ```
3. **Flutter Static Analysis & Tests:**
   ```bash
   flutter analyze lib/src/core/audio/ lib/src/features/games/imported/dark-island/ test/external_keyboard_and_dark_island_voice_test.dart
   flutter test test/external_keyboard_and_dark_island_voice_test.dart test/imported_games/dark-island/ test/system_audio_service_test.dart
   ```
4. **Rebuild Final Android Release APK (arm64):**
   ```bash
   flutter build apk --release --target-platform android-arm64
   ```
   Verify `build/app/outputs/flutter-apk/app-release.apk` is created cleanly and includes the bundled `assets/audio/games/dark-island/voices/{ar,en,fr,es}/` MP3 clips.
5. **Final Report to User:**
   - Report exact ElevenLabs Voice ID(s) & model used per language.
   - Report total generated clips (`796/796`), total compressed disk size (`MB`), bitrate/sample rate, LUFS target achieved.
   - Confirm zero `ffprobe`/silence failures, zero orphan assets (`check_orphan_audio_assets.mjs`), all Flutter analyzer/tests passing, and the final `app-release.apk` path + size (`MB`).

---

## 7. Complete Voice Manifest Reference (All 199 Cues × 4 Languages = 796 Clips)

> Also mirrored in machine-readable JSON at: `assets/voice_prompts/dark_island_cues_manifest.json`

### A. Controls, Modes, Walls, Cooldowns & Validation Alerts (53 cues)

| `#` | `cue_id` | Stitching Role | Tone Direction | Arabic (`ar`) | English (`en`) | French (`fr`) | Spanish (`es`) |
|---|---|---|---|---|---|---|---|
| 1 | `role_spectator` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | أنت متفرج الآن، استمتع بمتابعة المواجهة من الخطوط الخلفية. | You are spectating now. Follow the battle live from the sidelines. | Vous êtes spectateur. Suivez l'affrontement en direct. | Eres espectador ahora. Sigue la batalla desde la barrera. |
| 2 | `wait_match_start` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | استعد، نحن بانتظار إشارة البدء واختيار الحارس. | Get ready, waiting for the match to start and the guardian pick. | Préparez-vous, en attente du coup d'envoi et du choix de la gardienne. | Prepárate, esperando el inicio de la partida y la elección de guardiana. |
| 3 | `mode_defense` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | وضعية الدفاع مفعّلة! تحكّم بالميدان وتقدّم بحذر. | Defense mode active! Control the field and advance with caution. | Mode défense activé ! Contrôlez le terrain et avancez prudemment. | ¡Modo defensa activado! Controla el terreno y avanza con cautela. |
| 4 | `mode_attack` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | تم التحويل إلى وضعية الهجوم! استعد للضرب والمناورة. | Switched to attack mode! Get ready to strike and outmaneuver. | Mode attaque activé ! Préparez-vous à frapper et manœuvrer. | ¡Cambiado a modo ataque! Prepárate para golpear y maniobrar. |
| 5 | `match_paused` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | توقّفت المواجهة مؤقتاً بأمر الإدارة، بانتظار استئناف اللعب. | Match paused by the host. Standing by to resume play. | Partie mise en pause par l'hôte, en attente de reprise. | Partida pausada por el anfitrión, esperando reanudación. |
| 6 | `match_resumed` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | عادت المواجهة من جديد! المؤقتات تعمل الآن. | Play has resumed! All clocks are running again. | La partie reprend ! Tous les chronos sont relancés. | ¡Se reanuda el combate! Todos los relojes vuelven a correr. |
| 7 | `wall_collision` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | اصطدام بالجدار! الطريق مسدود من هذا الاتجاه. | Wall collision! The path is blocked that way. | Collision contre le mur ! La voie est bloquée. | ¡Choque contra el muro! El camino está bloqueado ahí. |
| 8 | `already_at_start` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | أنت عند بداية المسار، لا يمكنك التراجع أكثر. | You are at the start of the track. You cannot step back further. | Vous êtes au début de la piste, impossible de reculer plus. | Estás al inicio del camino, no puedes retroceder más. |
| 9 | `already_at_end` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | وصلت إلى نهاية المسار، عُد للخلف أو بدّل المنطقة. | End of the track reached. Step back or switch region. | Fin de piste atteinte, reculez ou changez de région. | Has llegado al final del camino, retrocede o cambia de región. |
| 10 | `cooldown_locked` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | سلاحك يلتقط أنفاسه! انتظر لحظات قبل الهجوم التالي. | Weapon cooling down! Wait briefly before your next strike. | Arme en recharge ! Patientez un instant avant la prochaine frappe. | ¡Arma en enfriamiento! Espera un momento antes de volver a atacar. |
| 11 | `attack_wait_2s` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | المجال مشغول بضربة أخرى، انتظر ثانيتين ثم انقضّ! | One attack is already locked in! Wait two seconds, then strike. | Une autre attaque est en cours, attendez deux secondes ! | ¡Ataque bloqueado por otro golpe! Espera dos segundos. |
| 12 | `attack_wait_1s` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | ثانية واحدة فقط ثم اهجم فوراً! | One second left, get ready to strike! | Plus qu'une seconde, préparez-vous à frapper ! | ¡Solo un segundo más y ataca! |
| 13 | `attack_ready_now` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | انتهت المهلة، اهجم الآن! | Cooldown clear, strike now! | Délai terminé, attaquez maintenant ! | ¡Tiempo cumplido, ataca ahora! |
| 14 | `no_attack_cards` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | نفدت بطاقات الهجوم لديك في هذه المرحلة! | You are out of attack cards for this phase! | Vous n'avez plus de cartes d'attaque pour cette phase ! | ¡Te quedaste sin cartas de ataque en esta fase! |
| 15 | `no_speed_cards` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | لا تملك بطاقة سرعة الآن. | No speed cards remaining. | Plus aucune carte de vitesse disponible. | No te quedan cartas de velocidad. |
| 16 | `no_invis_cards` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | لا تملك بطاقة اختفاء الآن. | No invisibility cards remaining. | Plus aucune carte d'invisibilité disponible. | No te quedan cartas de invisibilidad. |
| 17 | `no_rescue_cards` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | لا تملك بطاقة إنقاذ الآن. | No rescue cards remaining. | Plus aucune carte de sauvetage disponible. | No te quedan cartas de rescate. |
| 18 | `effect_already_active` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | هذا التأثير لا يزال نشطاً لديك بالفعل. | That effect is already active on you. | Cet effet est déjà actif sur vous. | Ese efecto ya está activo en ti. |
| 19 | `card_not_available` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | هذه القدرة غير متاحة في هذه المرحلة. | That ability is unavailable in this phase. | Cette capacité est indisponible dans cette phase. | Esa habilidad no está disponible en esta fase. |
| 20 | `out_of_range` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | الخصم خارج المدى أو الاتجاه! وجّه نظرك واقترب أكثر. | Target out of range or wrong facing direction! Turn and close the gap. | Cible hors de portée ou mauvais sens ! Tournez-vous et approchez. | ¡Objetivo fuera de alcance o mal orientado! Gira y acércate. |
| 21 | `engagement_disabled` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | أنت محاصر في اشتباك! الدفاع معطّل، نفّذ هجمة مضادة للأسفل فوراً! | Locked in combat! Defense is disabled, swipe down to counterattack! | Piégé au corps à corps ! Défense coupée, contre-attaquez vers le bas ! | ¡Atrapado en combate! Defensa desactivada, ¡contraataca hacia abajo! |
| 22 | `claim_encounter_ok` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | تم حجز المواجهة الفردية! الميدان لكما الآن. | Encounter claimed! It's one-on-one now. | Duel réservé ! Le face-à-face commence. | ¡Duelo reservado! El mano a mano es vuestro. |
| 23 | `claim_encounter_fail` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | تعذّر حجز المواجهة، شروط المسافة أو المرحلة غير مكتملة. | Cannot claim the encounter right now. | Impossible de réserver le duel pour l'instant. | No se puede reservar el enfrentamiento ahora. |
| 24 | `claim_encounter_free` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | انفك حجز المواجهة وعاد الميدان مفتوحاً. | Encounter claim released. The field is open again. | La réservation du duel est levée. | Se liberó la reserva del enfrentamiento. |
| 25 | `no_rescue_target` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | لا يوجد هارب مشتبك بحاجة للإنقاذ الآن. | No engaged runner needs rescuing right now. | Aucun fuyard engagé n'a besoin d'être secouru. | Ningún fugitivo atrapado necesita rescate ahora. |
| 26 | `solo_runner_no_allies` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | أنت الهارب الوحيد في هذه المرحلة، البطاقة تتحول للاختفاء في المرحلة الرابعة. | You are the lone runner here. Invisibility unlocks in phase four. | Vous êtes le seul fuyard. L'invisibilité arrive en phase quatre. | Eres el único fugitivo. La invisibilidad llega en la fase cuatro. |
| 27 | `no_active_effect` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | لا يوجد أي تأثير زمني مفعّل لديك الآن. | No timed effect is currently active. | Aucun effet temporaire n'est actif. | No tienes ningún efecto temporal activo. |
| 28 | `hold_for_airdrop` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | استمر بالضغط ثانية ونصف لفتح صندوق الإمداد. | Hold for one and a half seconds to unlock the supply crate. | Maintenez appuyé une seconde et demie pour ouvrir la caisse. | Mantén pulsado un segundo y medio para abrir el suministro. |
| 29 | `guardian_hidden_radar` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | الحارسة متخفية في الظلام الآن، موقعها مجهول! | The guardian is hidden in stealth! Location unknown. | La gardienne est dissimulée dans l'ombre, position inconnue ! | ¡La guardiana está oculta en sigilo, ubicación desconocida! |
| 30 | `guardian_away_silent` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | الخطر يتراجع، الحارسة تبتعد عنك. | The threat eases, the guardian is moving away. | La menace s'éloigne, la gardienne prend de la distance. | El peligro se aleja, la guardiana pierde distancia. |
| 31 | `no_companions_alive` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | لا يوجد هاربون أحياء في الميدان حالياً. | No runners detected in the field right now. | Aucun fuyard détecté sur le terrain. | No hay fugitivos en el terreno ahora mismo. |
| 32 | `turn_forward` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | تواجه الأمام الآن! | Facing forward now! | Vous faites face vers l'avant ! | ¡Mirando hacia adelante ahora! |
| 33 | `turn_backward` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | تواجه الخلف الآن! | Facing backward now! | Vous faites face vers l'arrière ! | ¡Mirando hacia atrás ahora! |
| 34 | `attack_available` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | المجال مفتوح للهجوم الآن! | Attack window open now! | Fenêtre d'attaque disponible maintenant ! | ¡Ataque disponible ahora! |
| 35 | `player_disconnected` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | انقطع اتصال أحد المنافسين، جاري انتظار عودته. | A competitor disconnected. Awaiting reconnection. | Un joueur a perdu la connexion, attente de son retour. | Un rival se desconectó. Esperando su regreso. |
| 36 | `player_reconnected` | `standalone` | Fast, crisp, responsive gameplay feedback (no sluggish preamble). | عاد اللاعب المفقود إلى أرض الجزيرة من جديد! | The disconnected player is back on the island! | Le joueur déconnecté est de retour sur l'île ! | ¡El jugador desconectado ha regresado a la isla! |
| 37 | `err_wrong_region` | `standalone` | Clear, brisk error/correction callout telling the player what happened or what to do next. | الحارسة في منطقة أخرى! انتقل إلى منطقتها أولاً ثم اهجم. | Guardian is in another zone! Switch to her zone first, then strike. | La gardienne est ailleurs ! Changez de zone avant d'attaquer. | ¡La guardiana está en otra zona! Muévete a su zona y ataca. |
| 38 | `err_wrong_direction` | `standalone` | Clear, brisk error/correction callout telling the player what happened or what to do next. | أنت لا تواجه الهدف! التفّ في اتجاهه ثم اهجم. | Wrong facing direction! Turn toward your target, then strike. | Mauvaise orientation ! Tournez-vous vers la cible pour frapper. | ¡Dirección opuesta! Gira hacia el objetivo y luego ataca. |
| 39 | `err_target_far` | `standalone` | Clear, brisk error/correction callout telling the player what happened or what to do next. | الهدف بعيد عنك! اقترب حتى عشرة أمتار ثم اهجم. | Target too far! Close in within ten meters, then strike. | Cible trop loin ! Approchez à dix mètres pour frapper. | ¡Objetivo lejos! Acércate a diez metros antes de atacar. |
| 40 | `err_guardian_engaged` | `standalone` | Clear, brisk error/correction callout telling the player what happened or what to do next. | لا يمكنك الهجوم الآن، الحارسة مشتبكة مع هارب آخر! | Cannot strike now, the guardian is locked in combat with another runner! | Attaque impossible, la gardienne est en duel avec un autre fuyard ! | ¡No puedes atacar ahora, la guardiana está en combate con otro fugitivo! |
| 41 | `err_friendly_fire` | `standalone` | Clear, brisk error/correction callout telling the player what happened or what to do next. | لا يمكنك مهاجمة هارب مثلك، هجومك للحارسة فقط! | No friendly fire! You can only attack the guardian. | Pas de tir allié ! Attaquez uniquement la gardienne. | ¡Sin fuego amigo! Solo puedes atacar a la guardiana. |
| 42 | `err_move_in_plane` | `standalone` | Clear, brisk error/correction callout telling the player what happened or what to do next. | لا يمكنك التحرك أثناء الإنزال الجوي، اقفز من الطائرة أولاً! | Cannot move during airborne drop! Jump from the plane first. | Déplacement bloqué en avion ! Sautez d'abord. | ¡No puedes moverte en el avión! Salta primero. |
| 43 | `err_plane_drop_ended` | `standalone` | Clear, brisk error/correction callout telling the player what happened or what to do next. | انتهت مهلة النزول من الطائرة. | Plane drop window has ended. | Le délai de saut est expiré. | El tiempo de salto ha terminado. |
| 44 | `err_game_not_ready` | `standalone` | Clear, brisk error/correction callout telling the player what happened or what to do next. | المباراة ليست جاهزة بعد، يجب وجود حارس وهارب حي. | Match not ready yet; a guardian and active runner are required. | Partie non prête, il faut une gardienne et un fuyard actif. | La partida aún no está lista, falta guardiana o fugitivo. |
| 45 | `err_player_eliminated` | `standalone` | Clear, brisk error/correction callout telling the player what happened or what to do next. | تم إقصاؤك من المواجهة ولا يمكنك تنفيذ هذا الفعل. | You have been eliminated and cannot perform this action. | Vous êtes éliminé et ne pouvez plus agir. | Has sido eliminado y no puedes realizar esa acción. |
| 46 | `err_self_rescue` | `standalone` | Clear, brisk error/correction callout telling the player what happened or what to do next. | لا يمكنك إنقاذ نفسك بهذه البطاقة. | You cannot rescue yourself with that card. | Impossible de vous secourir vous-même. | No puedes rescatarte a ti mismo. |
| 47 | `err_not_allowed` | `standalone` | Clear, brisk error/correction callout telling the player what happened or what to do next. | هذا الفعل غير متاح لك في هذه اللحظة. | This action is not allowed right now. | Cette action n'est pas autorisée maintenant. | Esta acción no está permitida ahora mismo. |
| 48 | `err_encounter_busy` | `standalone` | Clear, brisk error/correction callout telling the player what happened or what to do next. | المواجهة محجوزة لهارب آخر الآن. | The encounter is already claimed by another runner. | Le face-à-face est réservé par un autre fuyard. | El duelo está reservado por otro fugitivo. |
| 49 | `err_guardian_unavailable` | `standalone` | Clear, brisk error/correction callout telling the player what happened or what to do next. | الحارسة غير متاحة في الميدان الآن. | The guardian is unavailable right now. | La gardienne est indisponible pour l'instant. | La guardiana no está disponible ahora. |
| 50 | `err_no_attack_target` | `standalone` | Clear, brisk error/correction callout telling the player what happened or what to do next. | لا يوجد هدف متاح للهجوم الآن. | No valid target available to attack. | Aucune cible disponible pour l'attaque. | No hay objetivo disponible para atacar. |
| 51 | `err_airdrop_taken` | `standalone` | Clear, brisk error/correction callout telling the player what happened or what to do next. | سبقك لاعب آخر واستولى على صندوق الإمداد! | Someone beat you to the supply crate! | Un autre joueur a raflé la caisse avant vous ! | ¡Otro jugador se llevó el suministro antes! |
| 52 | `err_no_active_airdrop` | `standalone` | Clear, brisk error/correction callout telling the player what happened or what to do next. | لا يوجد صندوق إمداد نشط حالياً. | No supply crate is currently active. | Aucune caisse de ravitaillement active. | No hay ninguna caja de suministro activa. |
| 53 | `err_generic` | `standalone` | Clear, brisk error/correction callout telling the player what happened or what to do next. | تعذر تنفيذ هذا الطلب حالياً. | Unable to complete that action right now. | Action impossible pour le moment. | No se pudo completar esa acción ahora. |

### B. Airborne Drop & Match Start (8 cues)

| `#` | `cue_id` | Stitching Role | Tone Direction | Arabic (`ar`) | English (`en`) | French (`fr`) | Spanish (`es`) |
|---|---|---|---|---|---|---|---|
| 1 | `plane_welcome_runner` | `standalone` | Cinematic match-opening / drop briefing commentator energy. | وصلنا سماء الجزيرة! اقفز بالمسح للأسفل أو النقر مرتين قبل تحطم الطائرة! | Over the island now! Swipe down or double-tap to jump before crash! | Au-dessus de l'île ! Glissez vers le bas ou double-tapez pour sauter ! | ¡Sobrevolando la isla! ¡Desliza abajo o toca dos veces para saltar! |
| 2 | `plane_welcome_guardian` | `standalone` | Cinematic match-opening / drop briefing commentator energy. | بدأت المعركة! أنت حارس الجزيرة، ترقّب هبوط الهاربين من السماء! | The hunt begins! You are the guardian, await the runners' landing! | La chasse commence ! Vous êtes la gardienne, guettez l'atterrissage ! | ¡Comienza la caza! Eres la guardiana, espera el descenso de los fugitivos! |
| 3 | `plane_waiting_allies` | `standalone` | Cinematic match-opening / drop briefing commentator energy. | تم الهبوط بنجاح، بانتظار قفز بقية الهاربين. | Touchdown confirmed, waiting for the other runners to jump. | Atterrissage réussi, en attente des autres fuyards. | Aterrizaje seguro, esperando al resto de fugitivos. |
| 4 | `plane_jumped_self` | `prefix` | Energetic airborne touchdown callout trailing smoothly into region + distance. | قفزة موفقة! هبطت الآن مع لحظتين محميتين في | Clean jump! Touchdown with brief spawn shield in | Saut parfait ! Vous atterrissez avec protection brève dans | ¡Salto limpio! Aterrizas con protección inicial en |
| 5 | `plane_runner_jumped` | `standalone` | Cinematic match-opening / drop briefing commentator energy. | هارب جديد هبط للتو على الجزيرة! | A runner just touched down on the island! | Un fuyard vient d'atterrir sur l'île ! | ¡Un fugitivo acaba de aterrizar en la isla! |
| 6 | `plane_runner_crashed` | `standalone` | Cinematic match-opening / drop briefing commentator energy. | تأخر أحد الهاربين عن القفز وأُقصي في تحطم الطائرة! | A runner failed to jump in time and was eliminated! | Un fuyard a raté le saut et s'est écrasé ! | ¡Un fugitivo no saltó a tiempo y fue eliminado! |
| 7 | `plane_crash_self` | `standalone` | Cinematic match-opening / drop briefing commentator energy. | انتهى وقت الطائرة قبل القفز! تحطمت الطائرة وخسرت المواجهة. | Time ran out before jumping! The plane crashed and you are out. | Délai expiré dans l'avion ! Crash fatal et défaite. | ¡Se acabó el tiempo en el avión! Caíste eliminado. |
| 8 | `plane_all_landed` | `standalone` | Cinematic match-opening / drop briefing commentator energy. | اكتمل الإنزال الجوي، بدأت المطاردة الحقيقية! | Air drop complete! Let the real hunt begin! | Parachutage terminé ! La vraie traque commence ! | ¡Despliegue completo! ¡Que empiece la cacería! |

### C. Phases & Final Showdown (4 cues)

| `#` | `cue_id` | Stitching Role | Tone Direction | Arabic (`ar`) | English (`en`) | French (`fr`) | Spanish (`es`) |
|---|---|---|---|---|---|---|---|
| 1 | `phase_new_guardian` | `suffix` | Escalating tournament broadcast continuation right after 'Phase N'. | تنطلق الآن بحارسة جديدة وأقوى! | underway with a stronger guardian! | lancée avec une gardienne plus forte ! | arranca con una guardiana más fuerte! |
| 2 | `phase_final_runner` | `standalone` | High-stakes stadium / survival broadcaster announcement. | تأهلت بجدارة إلى المرحلة الخامسة الحاسمة! | You qualified for the final fifth phase! | Vous êtes qualifié pour l'ultime phase cinq ! | ¡Te clasificaste para la gran fase cinco final! |
| 3 | `phase_final_other` | `standalone` | High-stakes stadium / survival broadcaster announcement. | تأهل أحد الهاربين إلى المرحلة الخامسة الحاسمة! | A runner has reached the decisive final phase! | Un fuyard accède à l'ultime phase décisive ! | ¡Un fugitivo ha llegado a la fase final decisiva! |
| 4 | `phase_final_start` | `standalone` | High-stakes stadium / survival broadcaster announcement. | المرحلة الخامسة النهائية تبدأ الآن! المواجهة على أشدها! | The final fifth phase begins now! Showdown time! | La cinquième et dernière phase commence maintenant ! | ¡La quinta fase final empieza ahora! ¡Duelo decisivo! |

### D. Combat Strikes & Health Updates (6 cues)

| `#` | `cue_id` | Stitching Role | Tone Direction | Arabic (`ar`) | English (`en`) | French (`fr`) | Spanish (`es`) |
|---|---|---|---|---|---|---|---|
| 1 | `runner_attack_hit_self` | `standalone` | Sharp sports-commentator play-by-play strike reaction. | ضربة مباشرة متقنة على الحارسة! | Clean direct hit on the guardian! | Frappe directe réussie sur la gardienne ! | ¡Golpe directo perfecto sobre la guardiana! |
| 2 | `runner_attack_hit_other` | `standalone` | Sharp sports-commentator play-by-play strike reaction. | أحد الهاربين يسدد ضربة جريئة نحو الحارسة! | A bold strike lands on the guardian! | Un fuyard place une belle attaque sur la gardienne ! | ¡Un fugitivo conecta un golpe audaz sobre la guardiana! |
| 3 | `guardian_attack_hit_self` | `standalone_or_prefix` | Heavy combat hit warning; must flow naturally if followed immediately by '<N> strikes remaining for you'. | الحارسة تصيبك بضربة قاسية! احذر على حياتك! | The guardian lands a heavy blow on you! Watch out! | La gardienne vous inflige un coup sévère ! Attention ! | ¡La guardiana te alcanza con un golpe duro! ¡Cuidado! |
| 4 | `guardian_attack_hit_other` | `standalone` | Sharp sports-commentator play-by-play strike reaction. | الحارسة تصيب أحد الهاربين بضربة قوية! | The guardian strikes a runner hard! | La gardienne touche durement un fuyard ! | ¡La guardiana golpea con fuerza a un fugitivo! |
| 5 | `runner_struck_self_next` | `suffix` | Urgent melee cadence warning continuing right after 'Strike <N>'. | ، الضربة التالية بعد ثانيتين! | , next strike in two seconds! | , coup suivant dans deux secondes ! | , próximo golpe en dos segundos! |
| 6 | `runner_struck_other_prefix` | `prefix` | Play-by-play combat strike lead-in flowing straight into '<N>'. | تلقى أحد الهاربين الضربة | A runner took strike | Un fuyard subit la frappe | Un fugitivo recibió el golpe |

### E. Close-Range Engagement & Counterattacks (7 cues)

| `#` | `cue_id` | Stitching Role | Tone Direction | Arabic (`ar`) | English (`en`) | French (`fr`) | Spanish (`es`) |
|---|---|---|---|---|---|---|---|
| 1 | `engage_start_runner` | `standalone` | High-adrenaline melee callout (urgent warning on start, triumphant punch on counterattack). | اشتباك مباشر! لا يمكنك المشي، اسحب للأسفل للهجمة المضادة ودفع الحارس خمسة أمتار! | Close combat engaged! You cannot walk, swipe down to counterattack and push the guardian five meters back! | Combat rapproché engagé ! Impossible de fuir à pied, glissez vers le bas pour contre-attaquer et repousser la gardienne de cinq mètres ! | ¡Combate cuerpo a cuerpo! No puedes caminar, desliza abajo para contraatacar y empujar a la guardiana cinco metros atrás! |
| 2 | `engage_start_guardian` | `standalone` | High-adrenaline melee callout (urgent warning on start, triumphant punch on counterattack). | أمسكت بالهارب في قبضة الاشتباك! اسحب للأسفل لإنهاء المهمة! | You locked the runner in melee combat! Swipe down to finish the strike! | Vous bloquez le fuyard au corps à corps ! Glissez vers le bas pour frapper ! | ¡Atrapaste al fugitivo en combate! Desliza abajo para rematarlo! |
| 3 | `engage_start_other` | `standalone` | High-adrenaline melee callout (urgent warning on start, triumphant punch on counterattack). | اشتباك ناري يشتعل في الجزيرة! الحارس يطوّق أحد الهاربين! | Combat erupts on the island! The guardian has cornered a runner! | Un duel éclate sur l'île ! La gardienne a bloqué un fuyard ! | ¡Estalla un combate en la isla! ¡La guardiana ha acorralado a un fugitivo! |
| 4 | `engage_break_runner` | `standalone` | High-adrenaline melee callout (urgent warning on start, triumphant punch on counterattack). | يا لها من هجمة مضادة! دفعت الحارس خمسة أمتار للخلف وتنفّست الحرية! | Brilliant counterattack! You knocked the guardian back five meters and broke free! | Superbe contre-attaque ! Vous repoussez la gardienne de cinq mètres et vous libérez ! | ¡Gran contraataque! Empujaste cinco metros a la guardiana y quedaste libre! |
| 5 | `engage_break_guardian` | `standalone` | High-adrenaline melee callout (urgent warning on start, triumphant punch on counterattack). | هجمة مضادة خاطفة! تراجعت خمسة أمتار وانفلت الهارب من قبضتك! | Counterattack landed! You were pushed back five meters and lost the hold! | Contre-attaque subie ! Vous reculez de cinq mètres et le fuyard s'échappe ! | ¡Contraataque recibido! Retrocediste cinco metros y el fugitivo se liberó! |
| 6 | `engage_break_other` | `standalone` | High-adrenaline melee callout (urgent warning on start, triumphant punch on counterattack). | فكّ الهارب الحصار بهجمة مضادة رائعة ودفع الحارس للخلف! | The runner broke free with a sharp counterattack and pushed the guardian back! | Le fuyard s'est libéré par une contre-attaque nette ! | ¡El fugitivo rompió el cerco con un gran contraataque! |
| 7 | `engage_end` | `standalone` | High-adrenaline melee callout (urgent warning on start, triumphant punch on counterattack). | انفكّ الاشتباك وعادت المطاردة المفتوحة! | Combat engagement broken, open chase resumes! | L'engagement est rompu, la poursuite reprend ! | ¡Terminó el cuerpo a cuerpo, sigue la persecución! |

### F. Rescues, Eliminations & Match Finale (11 cues)

| `#` | `cue_id` | Stitching Role | Tone Direction | Arabic (`ar`) | English (`en`) | French (`fr`) | Spanish (`es`) |
|---|---|---|---|---|---|---|---|
| 1 | `rescue_self` | `standalone` | Emotional broadcast peak (heroic save, tense elimination, grand finale victory / defeat). | عملية إنقاذ بطولية! نُقلت سريعاً إلى المنطقة الوسطى الآمنة. | Heroic rescue! You were pulled safely to the center zone. | Sauvetage héroïque ! Vous rejoignez le Centre en sécurité. | ¡Rescate heroico! Te trasladaron a salvo a la zona Centro. |
| 2 | `rescue_by_self` | `standalone` | Emotional broadcast peak (heroic save, tense elimination, grand finale victory / defeat). | أنقذت رفيقك في اللحظة الحرجة ونقلته للمنطقة الآمنة! | Clutch save! You rescued your teammate to safety! | Sauvetage décisif ! Vous mettez votre équipier à l'abri ! | ¡Salvada decisiva! Pusiste a salvo a tu compañero. |
| 3 | `rescue_other` | `standalone` | Emotional broadcast peak (heroic save, tense elimination, grand finale victory / defeat). | إنقاذ خاطف! أحد الهاربين ينتقل إلى بر الأمان. | Quick rescue! A runner reaches safe ground. | Sauvetage éclair ! Un fuyard retrouve la zone sûre. | ¡Rescate relámpago! Un fugitivo llega a zona segura. |
| 4 | `runner_eliminated_self` | `standalone` | Emotional broadcast peak (heroic save, tense elimination, grand finale victory / defeat). | سقطت في الميدان وتم إقصاؤك من المباراة! | You fell in combat and have been eliminated! | Vous êtes tombé au combat et éliminé de la partie ! | ¡Has caído en combate y quedaste eliminado! |
| 5 | `runner_eliminated_other` | `standalone` | Emotional broadcast peak (heroic save, tense elimination, grand finale victory / defeat). | أُقصي أحد الهاربين من المنافسة! | One runner has been eliminated! | Un fuyard vient d'être éliminé ! | ¡Un fugitivo ha sido eliminado! |
| 6 | `guardian_defeated` | `standalone` | Emotional broadcast peak (heroic save, tense elimination, grand finale victory / defeat). | سقطت حارسة الظلام أخيراً! الانتصار يقترب خطوة جديدة! | The dark guardian falls! Victory draws closer! | La gardienne tombe enfin ! La victoire approche ! | ¡Cae la guardiana oscura! ¡La victoria está más cerca! |
| 7 | `match_won_runners` | `standalone` | Emotional broadcast peak (heroic save, tense elimination, grand finale victory / defeat). | نهاية أسطورية! نجح الهاربون في الصمود وحسموا المراحل الخمس! | Legendary finish! The runners conquered all five phases! | Final légendaire ! Les fuyards remportent les cinq phases ! | ¡Final legendario! ¡Los fugitivos superaron las cinco fases! |
| 8 | `match_won_guardian` | `standalone` | Emotional broadcast peak (heroic save, tense elimination, grand finale victory / defeat). | سيطرة مطلقة! الحارسة تحسم المعركة وتقصي جميع الهاربين! | Total dominance! The guardian sweeps every runner off the island! | Domination totale ! La gardienne élimine tous les fuyards ! | ¡Dominio absoluto! ¡La guardiana elimina a todos los fugitivos! |
| 9 | `match_stopped` | `standalone` | Emotional broadcast peak (heroic save, tense elimination, grand finale victory / defeat). | انتهت المباراة الآن وتوقفت المواجهة. | The match has ended now. | La partie est terminée. | La partida ha terminado. |
| 10 | `result_win` | `standalone` | Emotional broadcast peak (heroic save, tense elimination, grand finale victory / defeat). | مبروك الفوز! انتصار مستحق في جزيرة الظلام! | Victory! A well-earned triumph on Dark Island! | Victoire ! Un triomphe mérité sur l'Île Sombre ! | ¡Victoria! ¡Un triunfo merecido en la Isla Oscura! |
| 11 | `result_loss` | `standalone` | Emotional broadcast peak (heroic save, tense elimination, grand finale victory / defeat). | حظاً أوفر في المواجهة القادمة. | Better luck next match. | Meilleure chance pour la prochaine partie. | Mejor suerte en la próxima partida. |

### G. Power-Ups & Active Effects (10 cues)

| `#` | `cue_id` | Stitching Role | Tone Direction | Arabic (`ar`) | English (`en`) | French (`fr`) | Spanish (`es`) |
|---|---|---|---|---|---|---|---|
| 1 | `status_effect_speed` | `standalone` | Sleek tactical power-up notification. | بطاقة السرعة نشطة. | Speed boost is active. | Bonus de vitesse actif. | Efecto de velocidad activo. |
| 2 | `status_effect_invis` | `standalone` | Sleek tactical power-up notification. | بطاقة الاختفاء نشطة. | Invisibility is active. | Invisibilité active. | Invisibilidad activa. |
| 3 | `invis_self` | `standalone` | Sleek tactical power-up notification. | تفعّل الاختفاء! أصبحت شبحاً لدقيقة كاملة. | Invisibility active! You vanish for one full minute. | Invisibilité activée ! Vous disparaissez pendant une minute. | ¡Invisibilidad activada! Desapareces durante un minuto. |
| 4 | `invis_other` | `standalone` | Sleek tactical power-up notification. | توارى أحد اللاعبين في الظل لمدة دقيقة! | A competitor vanishes into stealth for a minute! | Un joueur se fond dans l'ombre pendant une minute ! | ¡Un competidor se oculta en las sombras un minuto! |
| 5 | `invis_end_self` | `standalone` | Sleek tactical power-up notification. | انتهى وقت الاختفاء، عُدت ظاهراً للجميع! | Invisibility expired! You are visible again. | Invisibilité terminée, vous êtes de nouveau visible ! | ¡Se acabó la invisibilidad, vuelves a ser visible! |
| 6 | `invis_end_other` | `standalone` | Sleek tactical power-up notification. | انكشف الاختفاء وعاد أحد اللاعبين إلى الظهور! | Stealth wears off and a competitor reappears! | La furtivité se dissipe, un joueur redevient visible ! | ¡Termina el sigilo y un rival vuelve a aparecer! |
| 7 | `speed_self` | `standalone` | Sleek tactical power-up notification. | تفعّلت السرعة الفائقة! خطوة مضاعفة لدقيقتين! | Hyper speed activated! Double steps for two minutes! | Super vitesse activée ! Double pas pendant deux minutes ! | ¡Velocidad turbo activada! Paso doble durante dos minutos! |
| 8 | `speed_other` | `standalone` | Sleek tactical power-up notification. | اندفاع خاطف! فعّل أحد اللاعبين زيادة السرعة لدقيقتين! | Sudden surge! Someone triggered speed boost for two minutes! | Accélération soudaine ! Un joueur active la vitesse ! | ¡Impulso veloz! Alguien activó la velocidad dos minutos! |
| 9 | `speed_end_self` | `standalone` | Sleek tactical power-up notification. | انتهى مفعول السرعة، عادت حركتك للوتيرة العادية. | Speed boost ended, pace back to normal. | Fin de la vitesse, retour à l'allure normale. | Terminó la velocidad, vuelves al ritmo normal. |
| 10 | `speed_end_other` | `standalone` | Sleek tactical power-up notification. | تراجع مفعول السرعة لدى أحد اللاعبين. | A player's speed boost has worn off. | Le bonus de vitesse d'un joueur prend fin. | El aumento de velocidad de un jugador ha terminado. |

### H. Supply Crate (Airdrop) (6 cues)

| `#` | `cue_id` | Stitching Role | Tone Direction | Arabic (`ar`) | English (`en`) | French (`fr`) | Spanish (`es`) |
|---|---|---|---|---|---|---|---|
| 1 | `airdrop_too_far` | `standalone` | Clear supply crate broadcast / warning. | أنت بعيد عن صندوق الإمداد، اقترب خطوات إضافية. | Too far from the supply crate. Move closer first. | Trop loin de la caisse de ravitaillement, approchez davantage. | Estás muy lejos de la caja de suministro, acércate más. |
| 2 | `airdrop_near_hint` | `standalone` | Clear supply crate broadcast / warning. | صندوق الإمداد أمامك! اضغط مطولاً لفتحه. | Supply crate right ahead! Long-press to unlock. | Caisse de ravitaillement juste devant ! Appuyez longuement. | ¡Caja de suministro delante! Mantén pulsado para abrirla. |
| 3 | `airdrop_spawned` | `prefix` | Excited supply-drop lead-in flowing straight into region or reward clip. | إنزال إمداد ثمين يسقط الآن في | Valuable supply crate dropping now in | Ravitaillement précieux largué dans | ¡Caja de suministro valiosa cayendo ahora en |
| 4 | `airdrop_claimed_runner` | `prefix` | Excited supply-drop lead-in flowing straight into region or reward clip. | التقط أحد الهاربين صندوق الإمداد وحصل على | A runner secured the supply crate and earned | Un fuyard rafle la caisse et obtient | ¡Un fugitivo tomó el suministro y consiguió |
| 5 | `airdrop_claimed_guardian` | `prefix` | Excited supply-drop lead-in flowing straight into region or reward clip. | استولت الحارسة على صندوق الإمداد وحصلت على | The guardian seized the supply crate and gained | La gardienne s'empare du ravitaillement et gagne | ¡La guardiana capturó el suministro y obtuvo |
| 6 | `airdrop_expired` | `standalone` | Clear supply crate broadcast / warning. | فاتت الفرصة، انتهت صلاحية صندوق الإمداد واختفى! | Chance missed! The supply crate expired and vanished! | Occasion manquée, la caisse vient de disparaître ! | ¡Oportunidad perdida, la caja desapareció! |

### I. Supply Crate Rewards (Stitching Suffixes) (5 cues)

| `#` | `cue_id` | Stitching Role | Tone Direction | Arabic (`ar`) | English (`en`) | French (`fr`) | Spanish (`es`) |
|---|---|---|---|---|---|---|---|
| 1 | `reward_attack` | `suffix` | Upbeat commentator reveal completing airdrop_claimed sentences smoothly. | بطاقة هجوم إضافية! | an extra attack card! | une carte d'attaque supplémentaire ! | ¡una carta de ataque adicional! |
| 2 | `reward_speed` | `suffix` | Upbeat commentator reveal completing airdrop_claimed sentences smoothly. | بطاقة سرعة مضاعفة! | a speed boost card! | une carte de vitesse doublée ! | ¡una carta de velocidad doble! |
| 3 | `reward_invisibility` | `suffix` | Upbeat commentator reveal completing airdrop_claimed sentences smoothly. | بطاقة اختفاء نادرة! | a rare invisibility card! | une rare carte d'invisibilité ! | ¡una rara carta de invisibilidad! |
| 4 | `reward_health` | `suffix` | Upbeat commentator reveal completing airdrop_claimed sentences smoothly. | حقيبة إسعاف وشفاء! | a medical healing kit! | une trousse de soin ! | ¡un botiquín de curación! |
| 5 | `reward_extra` | `suffix` | Upbeat commentator reveal completing airdrop_claimed sentences smoothly. | عتاداً إضافياً! | bonus gear! | du matériel bonus ! | ¡equipo adicional! |

### J. Guardian Proximity Alerts (10m / 8m / 5m) (6 cues)

| `#` | `cue_id` | Stitching Role | Tone Direction | Arabic (`ar`) | English (`en`) | French (`fr`) | Spanish (`es`) |
|---|---|---|---|---|---|---|---|
| 1 | `prox_approach_10` | `standalone` | Urgent escalating tension alert (5m = highest urgency) without yelling distortion. | تنبيه! الحارس يقترب منك على بعد عشرة أمتار! | Alert! Guardian closing in at ten meters! | Alerte ! La gardienne approche à dix mètres ! | ¡Alerta! ¡La guardiana se acerca a diez metros! |
| 2 | `prox_approach_8` | `standalone` | Urgent escalating tension alert (5m = highest urgency) without yelling distortion. | احذر! الحارس صار على بعد ثمانية أمتار فقط! | Watch out! Guardian only eight meters away! | Attention ! La gardienne n'est plus qu'à huit mètres ! | ¡Cuidado! ¡La guardiana está a solo ocho metros! |
| 3 | `prox_approach_5` | `standalone` | Urgent escalating tension alert (5m = highest urgency) without yelling distortion. | خطر داهم! الحارس خلفك أو أمامك على مسافة خمسة أمتار! | Immediate danger! Guardian within five meters! | Danger imminent ! La gardienne est à cinq mètres ! | ¡Peligro inminente! ¡La guardiana a cinco metros! |
| 4 | `prox_retreat_10` | `standalone` | Measured relief / tension easing callout. | الحارس يتراجع الآن لمسافة عشرة أمتار. | Guardian pulling back to ten meters. | La gardienne s'écarte à dix mètres. | La guardiana se aleja a diez metros. |
| 5 | `prox_retreat_8` | `standalone` | Measured relief / tension easing callout. | الحارس يبتعد نحو ثمانية أمتار. | Guardian stepping back to eight meters. | La gardienne s'éloigne à huit mètres. | La guardiana retrocede a ocho metros. |
| 6 | `prox_retreat_5` | `standalone` | Measured relief / tension easing callout. | الحارس يبتعد الآن عن مسافة خمسة أمتار. | Guardian moving past five meters away. | La gardienne s'écarte des cinq mètres. | La guardiana se aparta de los cinco metros. |

### K. Mode Gesture Hints & Full Gesture Help (6 cues)

| `#` | `cue_id` | Stitching Role | Tone Direction | Arabic (`ar`) | English (`en`) | French (`fr`) | Spanish (`es`) |
|---|---|---|---|---|---|---|---|
| 1 | `gesture_help_all` | `standalone` | Clear, steady, reassuring tactical briefing tone — easily intelligible during action. | إصبع واحد: للأعلى أو الأسفل أو اليسار للتحرك والبطاقات، ولليمين لتبديل الدفاع والهجوم. إصبعان: للأعلى للرادار، وللأسفل للرفاق أو التأثير، ولليسار لعكس الاتجاه، ولليمين لحجز المواجهة أو وقت التأثير. نقر مرتين لقراءة حالتك، وضغط مطول لفتح الإمداد. | One finger: up, down, or left to move and play cards, right switches defence and attack. Two fingers: up for radar, down for allies or effect timer, left to turn around, right to claim encounter or check timer. Double-tap reads live status, long-press opens crates. | Un doigt : haut, bas ou gauche pour agir, droite bascule défense et attaque. Deux doigts : haut pour le radar, bas pour alliés ou effet, gauche demi-tour, droite duel ou minuteur. Double tap pour l'état, appui long pour la caisse. | Un dedo: arriba, abajo o izquierda para moverte o usar cartas, derecha alterna defensa y ataque. Dos dedos: arriba para radar, abajo para aliados o efecto, izquierda girar, derecha duelo o tiempo. Doble toque estado, mantener abrir caja. |
| 2 | `hint_defense_full` | `standalone` | Clear, steady, reassuring tactical briefing tone — easily intelligible during action. | وضع الدفاع: للأعلى للتقدم، للأسفل للتقهقر، لليسار للمنطقة التالية، ولليمين للهجوم. | Defense mode: swipe up forward, down back, left next zone, right attack mode. | Mode défense : haut avancer, bas reculer, gauche région suivante, droite attaque. | Modo defensa: arriba avanzar, abajo retroceder, izquierda siguiente zona, derecha ataque. |
| 3 | `hint_attack_guardian` | `standalone` | Clear, steady, reassuring tactical briefing tone — easily intelligible during action. | وضع الهجوم: للأعلى للاختفاء، للأسفل للهجوم، لليسار للسرعة، ولليمين للدفاع. | Attack mode: swipe up invisibility, down attack, left speed, right defense mode. | Mode attaque : haut invisibilité, bas attaquer, gauche vitesse, droite défense. | Modo ataque: arriba invisibilidad, abajo atacar, izquierda velocidad, derecha defensa. |
| 4 | `hint_attack_rescue` | `standalone` | Clear, steady, reassuring tactical briefing tone — easily intelligible during action. | وضع الهجوم: للأعلى لإنقاذ مشتبك، للأسفل للهجوم، لليسار للسرعة، ولليمين للدفاع. | Attack mode: swipe up rescue, down attack, left speed, right defense mode. | Mode attaque : haut sauvetage, bas attaquer, gauche vitesse, droite défense. | Modo ataque: arriba rescate, abajo atacar, izquierda velocidad, derecha defensa. |
| 5 | `hint_attack_stealth` | `standalone` | Clear, steady, reassuring tactical briefing tone — easily intelligible during action. | وضع الهجوم: للأعلى للاختفاء، للأسفل للهجوم، لليسار للسرعة، ولليمين للدفاع. | Attack mode: swipe up invisibility, down attack, left speed, right defense mode. | Mode attaque : haut invisibilité, bas attaquer, gauche vitesse, droite défense. | Modo ataque: arriba invisibilidad, abajo atacar, izquierda velocidad, derecha defensa. |
| 6 | `hint_attack_basic` | `standalone` | Clear, steady, reassuring tactical briefing tone — easily intelligible during action. | وضع الهجوم: للأسفل للهجوم، لليسار للسرعة، ولليمين للعودة للدفاع. | Attack mode: swipe down attack, left speed, right back to defense. | Mode attaque : bas attaquer, gauche vitesse, droite retour défense. | Modo ataque: abajo atacar, izquierda velocidad, derecha volver a defensa. |

### L. Island Regions (Stitching Fragments) (5 cues)

| `#` | `cue_id` | Stitching Role | Tone Direction | Arabic (`ar`) | English (`en`) | French (`fr`) | Spanish (`es`) |
|---|---|---|---|---|---|---|---|
| 1 | `region_north` | `fragment` | Crisp geographical callout, steady pacing for stitching after zone-intro prefixes. | المنطقة الشمالية | North Zone | Zone Nord | Zona Norte |
| 2 | `region_south` | `fragment` | Crisp geographical callout, steady pacing for stitching after zone-intro prefixes. | المنطقة الجنوبية | South Zone | Zone Sud | Zona Sur |
| 3 | `region_east` | `fragment` | Crisp geographical callout, steady pacing for stitching after zone-intro prefixes. | المنطقة الشرقية | East Zone | Zone Est | Zona Este |
| 4 | `region_west` | `fragment` | Crisp geographical callout, steady pacing for stitching after zone-intro prefixes. | المنطقة الغربية | West Zone | Zone Ouest | Zona Oeste |
| 5 | `region_center` | `fragment` | Crisp geographical callout, steady pacing for stitching after zone-intro prefixes. | المنطقة الوسطى | Center Zone | Zone Centre | Zona Centro |

### M. Units & Grammatical Connectors (Stitching Fragments) (11 cues)

| `#` | `cue_id` | Stitching Role | Tone Direction | Arabic (`ar`) | English (`en`) | French (`fr`) | Spanish (`es`) |
|---|---|---|---|---|---|---|---|
| 1 | `unit_meters` | `fragment` | Tightly trimmed grammatical connector/unit matching narrator pitch and speed cleanly. | متر | meters | mètres | metros |
| 2 | `unit_phase_prefix` | `fragment` | Tightly trimmed grammatical connector/unit matching narrator pitch and speed cleanly. | المرحلة | Phase | Phase | Fase |
| 3 | `unit_strikes_left_guardian` | `fragment` | Tightly trimmed grammatical connector/unit matching narrator pitch and speed cleanly. | ضربات متبقية للحارسة | strikes left on guardian | coups restants pour la gardienne | golpes restantes de la guardiana |
| 4 | `unit_strikes_left_self` | `fragment` | Tightly trimmed grammatical connector/unit matching narrator pitch and speed cleanly. | ضربات متبقية لك | strikes remaining for you | coups restants pour vous | golpes restantes para ti |
| 5 | `unit_radar_guardian_is_in` | `fragment` | Tightly trimmed grammatical connector/unit matching narrator pitch and speed cleanly. | رادار: الحارسة الآن في | Radar: guardian spotted in | Radar : la gardienne est en | Radar: guardiana detectada en |
| 6 | `unit_radar_runner_in` | `fragment` | Tightly trimmed grammatical connector/unit matching narrator pitch and speed cleanly. | أحد الهاربين رُصد في | Runner spotted in | Fuyard détecté en | Fugitivo detectado en |
| 7 | `unit_minutes_left` | `fragment` | Tightly trimmed grammatical connector/unit matching narrator pitch and speed cleanly. | دقيقة و | minutes and | minutes et | minutos y |
| 8 | `unit_seconds_left` | `fragment` | Tightly trimmed grammatical connector/unit matching narrator pitch and speed cleanly. | ثانية متبقية | seconds left | secondes restantes | segundos restantes |
| 9 | `unit_jump_seconds_left` | `fragment` | Tightly trimmed grammatical connector/unit matching narrator pitch and speed cleanly. | ثوانٍ متبقية للقفز! | seconds left to jump! | secondes pour sauter ! | segundos para saltar! |
| 10 | `unit_attack_wait_seconds` | `fragment` | Tightly trimmed grammatical connector/unit matching narrator pitch and speed cleanly. | ثوانٍ ثم اهجم! | seconds then strike! | secondes avant de frapper ! | segundos y ataca! |
| 11 | `unit_strike_num_prefix` | `fragment` | Tightly trimmed grammatical connector/unit matching narrator pitch and speed cleanly. | الضربة | Strike | Frappe | Golpe |

### N. Dynamic Stitched Numbers `num_0` through `num_60` (61 cues)

- **Cue IDs:** `num_0`, `num_1`, `num_2`, ..., `num_60`
- **Filenames:** `assets/audio/games/dark-island/voices/{lang}/di_voice_num_{N}.mp3` (`0 <= N <= 60`)
- **Stitching Role:** `fragment` (distances `0..50m`, phases `1..5`, guardian/runner strikes `0..N`, timer minutes `0..2`, countdown/timer seconds `0..60`)
- **Synthesis Rule:** Generate clean, neutral, steady-pace spoken numerals in `{"ar", "en", "fr", "es"}`. Remember to **test isolated single digits (`0`, `1`, `2`, `5`, `15`, `60`) first** — if ElevenLabs renders bare `"1"`/`"2"` unnaturally when isolated, pass clear spelled words (e.g. `صِفْر` / `وَاحِد` / `اِثْنَان` ... `سِتُّونَ`, `"zero"` / `"one"` / `"two"`, `"zéro"` / `"un"` / `"deux"`, `"cero"` / `"uno"` / `"dos"`) at synthesis time while saving strictly as `di_voice_num_{N}.mp3`!

---

**End of Master Prompt — Execute completely, verify rigorously, compress cleanly, and deliver the final APK.**
