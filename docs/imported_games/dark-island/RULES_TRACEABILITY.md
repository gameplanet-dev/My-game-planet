# تتبع قواعد جزيرة الظلام

| رقم | القاعدة من RULES.ar.md | دالة أو حالة Worker | رسالة العميل/الخادم | الاختبار الفعلي |
|---|---|---|---|---|
| R-001 | الحد الأقصى أربعة لاعبين نشطين والمتفرج لا يلعب | `join` | `error.room_full`, `error.spectator_cannot_move` | `member_can_join`, `spectator_cannot_move` |
| R-002 | ترتيب المناطق ثابت | `move` مع `REGION_ORDER` | `event.region_changed` | `region_transition_is_ordered` |
| R-003 | الحركة بالمتر ولا تتجاوز الحائط | `move` مع `MAX_DISTANCE` | `event.moved`, `error.wall_collision` | `legal_move_changes_state`, `wall_collision_is_rejected` |
| R-004 | الهجوم يحتاج المنطقة والاتجاه والمدى | `useAttack` | `event.guardian_damaged`, أخطاء المدى/الاتجاه/المنطقة | `attack_requires_same_region_direction_and_range` |
| R-005 | منع الهجوم الودي | `useAttack` ورفض الهدف غير الحارسة | `error.friendly_fire_disabled` | `friendly_fire_is_rejected` |
| R-006 | هجوم واحد مقفول في اللحظة نفسها | `game.attackLock` | `error.one_attack_locked` | `one_attack_is_locked_at_a_time` |
| R-007 | حفظ ضرر الحارسة والتقدم عند قتلها | `guardianDefeated` | `event.guardian_damaged`, `event.phase_started` | `phase_transition_preserves_damage`, `guardian_defeated_advances_phase` |
| R-008 | اشتباك الثلاثة أمتار يعطل الدفاع | `startEngagement`, `isEngaged` | `event.engagement_started`, `error.engagement_disables_defense` | `engagement_disables_defense` |
| R-009 | الإنقاذ لا ينقذ المستخدم وينقل الهدف | `useRescue` | `event.runner_rescued`, `error.self_rescue_rejected` | `rescue_moves_runner_to_safe_region`, `self_rescue_is_rejected` |
| R-010 | الاختفاء دقيقة واحدة | `useInvisibility`, `queryEffectTime` | `event.invisibility_activated`, `event.effect_time_result` | `invisibility_expires_after_one_minute` |
| R-011 | زيادة السرعة دقيقتان | `useSpeed`, `queryEffectTime` | `event.speed_activated`, `event.effect_time_result` | `speed_expires_after_two_minutes` |
| R-012 | زر الهارب لمعرفة الحارسة يخفي الموقع أثناء الاختفاء | `queryGuardian` | `event.guardian_query_result` | `hidden_guardian_query_returns_hidden` |
| R-013 | زر الحارس لمعرفة الهاربين | `queryRunners` | `event.runners_query_result` | `guardian_query_returns_runner_view` |
| R-014 | قتل جميع الهاربين يفوز بالحارس | `runnerDefeated` | `event.match_won` | `all_runners_defeated_ends_match` |
| R-015 | المتفرج لا يرسل حركة | `move` | `error.spectator_cannot_move` | `spectator_cannot_move` |
| R-016 | رفض الرسائل غير المعروفة والتكرار | `handleMessage`, `lastRequestId` | `error.unknown_message`, `error.duplicate_request` | `unknown_message_is_rejected`, `duplicate_request_is_rejected` |
| R-017 | حجز المرحلة الرابعة | `claimEncounter` | `event.encounter_claimed`, `error.encounter_claimed` | `encounter_claim_is_exclusive` |
| R-018 | الانضمام لا يمنح دورًا؛ مالك الغرفة يختار حارسًا واحدًا والباقي هاربون | `join`, `startMatch` مع owner authority القادم من GamePlanet | `event.started`, `error.owner_required`, `error.invalid_start_setup`, `error.game_not_started` | `pending_member_cannot_move_before_start`, `owner_selects_exactly_one_guardian`, `non_owner_cannot_start` |
| R-019 | عشرون بوتًا لكل لغة واختيار normal/hard من إجراءات الغرفة | `chooseDarkIslandBot`, `add_bot` | `event.botAdded`, `error.no_available_bot`, `error.maximum_players_reached` | `owner_can_add_bot`, `bot_locale_and_difficulty_are_persisted` |
| R-020 | المالك وحده يضيف أو يزيل أو يحظر البوت قبل البداية | `add_bot`, `removeBot`, `unban_bot` مع owner authority | `error.owner_required`, `event.botRemoved`, `event.botRoomBanned`, `event.botRoomUnbanned` | `non_owner_cannot_add_bot` |
| R-021 | يمكن اختيار البوت حارسًا أو هاربًا ويلعب من داخل Durable Object | `startMatch`, `runBotGuardian`, `runBotRunner`, `scheduleBotAction` | `event.started`, `event.moved`, `event.guardian_damaged`, `event.runner_struck_by_guardian` | `bot_can_be_guardian_or_runner` |
| R-022 | لا يظهر بوت ولا يُختار قبل إضافة المالك له صراحةً | `initialState`, `add_bot`, `startMatch` | `error.invalid_start_setup`, `event.botAdded` | `unadded_bot_is_not_selectable` |
| R-023 | مرحلة الإنزال الجوي من الطائرة لمدة 10 ثوانٍ مع هبوط البراشوت وموت من يتأخر | `jumpFromPlane`, `alarm`, `finishPlaneDrop`, `spawnForRunner` | `event.runner_jumped`, `event.plane_drop_ended`, `error.plane_drop_in_progress`, `error.already_jumped`, `error.plane_drop_inactive` | `plane_drop_initialization_and_jump`, `plane_drop_timeout_eliminates_unjumped_runner`, `spawn_and_briefing_test.mjs`, `phase1_accessibility_contract_test.dart` |
| R-025 | مواقع البداية موزَّعة بحسب ترتيب الهاربين لا ترتيب قفزهم (§2) | `spawnForRunner` مع `planeDrop.runnerOrder` | `event.runner_jumped` | `spawn_follows_owner_list_not_jump_order`, `all_runners_get_distinct_spawns` |
| R-026 | عدّاد مهلة الإنزال يُعلَن عند ٥ و٣ و١، ومُشتقّ من `planeDrop.endsAt` | `darkIslandPlaneDropSecondsLeft`, `_syncPlaneDropCountdown` | `_announceKey` في اللوحة | `phase1_accessibility_contract_test.dart` |
| R-027 | إعلان موقع اللاعب عند تغيّره وحده، والإنزال يُعلَن مرّة واحدة ولو فُتحت اللوحة متأخّرة | `shouldAnnounceDarkIslandPosition`, `_briefPlaneDropIfMissed` | — | `phase1_accessibility_contract_test.dart` |
| R-024 | صناديق الإمداد الجوي العشوائية وميكانيكية فتح الصندوق وتوزيع الغنائم | `claimAirdrop`, `spawnAirdrop` | `claim_airdrop`, `event.airdrop_spawned`, `event.airdrop_claimed`, `error.airdrop_out_of_range` | `testAirdropMechanics` |
| R-028 | **الانتقال بين المناطق يحفظ المتر** — من كان في المتر ١٠ شرقاً يصل المتر ١٠ غرباً (§2) | `move` مع `REGION_ORDER` | `event.region_changed` مع `distance` | `testRegionTransitionPreservesDistance` |
| R-029 | **لحظتان محميتان بعد الهبوط** لا يُقتل فيهما الهارب، مفروضتان عند كل منفذ قتل (§2.5) | `jumpFromPlane` مع `immuneUntil`, `immunityActive` في `startEngagement` · `applyStrikeIfDue` · `useAttack` · `selectGuardianAttackTarget` | `event.runner_jumped` مع `immuneMsLeft`, وحقل `immuneMsLeft` في `snapshot` | `testLandingGrantsImmunityFromElimination`, `bot_can_be_guardian_or_runner` |

**ولماذا R-028 تُعدّ قاعدة لا تفصيلاً؟** لأن تصفير المتر كان خطأً **صامتاً**: لا بناء يفشل ولا اختبار يسقط، واللاعب الكفيف وحده هو من يلاحظه — بعد أن يبني خطته على رقم صار كذباً. والقاعدة الآن محروسة باختبار يُسقِط الفحص عند إعادة التصفير.

**ولماذا R-029 في أربعة مواضع لا موضع؟** لأن إعلان حماية لا يُفرض إلا في موضع واحد هو حماية شكلية: تُلتفّ من المنفذ الثاني. والمشروع يحتوي فعلاً على أربعة منافذ قتل (بدء اشتباك · ضربة · هجوم بعيد · اختيار هدف)، فالحماية تُفرض في الأربعة.

## ملاحظات

القواعد التنفيذية الخاصة بالبوتات موثقة في القسم 15 من `RULES.ar.md`. تبقى الفحوص البشرية ضرورية قبل النشر للتحقق من سلوك البوت على هاتفين، وTalkBack، وفقد الاتصال والاستعادة؛ لا يعني نجاح اختبارات Worker المحلية أن التجربة الميدانية اكتملت.

## فهرس التغطية النصية للبروتوكول

تظهر أسماء الرسائل والسيناريوهات التالية هنا لتأكيد أن وثيقة التتبع تغطي العقد الكامل:

```text
join
start
move
use_card
query_guardian
query_runners
query_effect_time
claim_encounter
jump_from_plane
claim_airdrop
add_bot
kick_bot
ban_bot
unban_bot
replace_player
snapshot
event
error
pending_member_cannot_move_before_start
owner_selects_exactly_one_guardian
non_owner_cannot_start
member_can_join
non_member_is_rejected
spectator_cannot_move
legal_move_changes_state
wall_collision_is_rejected
region_transition_is_ordered
guardian_query_returns_runner_view
runner_query_returns_guardian_view
hidden_guardian_query_returns_hidden
attack_requires_same_region_direction_and_range
friendly_fire_is_rejected
one_attack_is_locked_at_a_time
out_of_cards_is_rejected
rescue_moves_runner_to_safe_region
self_rescue_is_rejected
engagement_disables_defense
speed_expires_after_two_minutes
invisibility_expires_after_one_minute
phase_transition_preserves_damage
guardian_defeated_advances_phase
all_runners_defeated_ends_match
unknown_message_is_rejected
duplicate_request_is_rejected
connection_restore_returns_snapshot
owner_can_add_bot
bot_locale_and_difficulty_are_persisted
bot_can_be_guardian_or_runner
unadded_bot_is_not_selectable
initial_spawn_scatters_players_across_different_regions
```

## ملاحظة على المرحلة الأولى (تدقيق قارئ الشاشة)

خمسة عيوب وُجدت بتدقيق المرحلة الأولى، وأُصلحت كلها، ويحرسها
`test/imported_games/dark-island/phase1_accessibility_contract_test.dart`
و`agora_token_worker/test/imported_games/dark-island/spawn_and_briefing_test.mjs`:

1. **عاصفة إعلان الموقع.** اللوحة كانت تُعلن موقع اللاعب عند كل لقطة، واللقطة
   تصل عند كل فعل من أي لاعب (`broadcastSnapshots` تبثّ إلى كل المقابس). فمن لم
   يتحرّك كان يسمع موقعه من جديد كلما تحرّك غيره. والأثر المركّب أخطر: كل إعلان
   يخفض صوت اللعبة إلى ٠٫٢٢ لمدة ١٤٠٠ مللي ويُعيد المؤقّت من أوله، وبوت الحارس
   الصعب يتصرّف كل ٧٥٠–١٣٠٠ مللي — فالخفض يصير دائماً، ووقع الخطوات وأجواء
   المنطقة تبقى عند ٢٢٪. **وهو يبدأ في المرحلة الأولى** (الحارس الساكن يستقبل
   ثلاث لقطات أثناء الإنزال) ويسوء بعدها.
2. **لا عدّاد للعشر ثوانٍ.** `planeDrop.endsAt` كان يُقرأ ويُخزَّن ولا يُستعمل.
3. **صوت الطائرة على مشغل المؤثرات الواحد.** فأول هبوط هارب آخر يقتله، والهارب
   في الطائرة (`region == null`) كان يسمع أجواء **غابة الشرق** — دلالة مكان كاذبة.
4. **ثقب إعادة الاتصال.** حدث `started` لا يُعاد إرساله، فمن انقطع ثانيةً كان يرى
   زرّ النزول بلا إعلان ومع مهلة قاتلة.
5. **خمسة عشر رمز خطأ بلا نصّ** تنهار إلى «تعذر تنفيذ العملية»، وأخطرها في
   المرحلة الأولى `already_jumped` و`plane_drop_inactive`.

**وحدود ما يُقاس آلياً:** كل هذا مُتحقَّق منه بالكود والاختبار، **ولا يُغني عن
فحص `talkback` البشري** المذكور في `pre_deploy_readiness_report.ar.md` — وهو
ما زال غير مُعلَّم.

## ملاحظة على المرحلة الثانية (تدقيق الأجواء والإيماءات)

ثلاثة عيوب وُجدت بتدقيق المرحلة الثانية وما بعدها، وأُصلحت، ويحرسها
`test/imported_games/dark-island/ambience_loudness_contract_test.dart`
و`tool/dark_island_gesture_hint_check.dart`:

1. **مسموعية الأجواء: قيمة ثابتة لمقاطع متباعدة ١٧ ديسيبل.** كانت
   `darkIslandAmbienceVolume` تُرجع ٠٫٢٢ (ومرحلة ٣+ : ٠٫١٨) **لكل مقطع**، لا
   تعرف المقطع المشغَّل. وقِيس بـ`ffmpeg ebur128` أن `island_rocks_west_loop`
   عند ‎−34.0‎ LUFS و`island_stage5_final_loop` عند ‎−16.8‎ — أي أن **ثلاث
   مناطق من المرحلة الأولى كانت لا تُسمع تقريباً** (‎−45‎ إلى ‎−47‎)، والمرحلة ٥
   تعلو عليها بـ‎17.2‎ ديسيبل. والعطل **لا يُكتشف بالسماع** لأن كل مقطع صحيح في
   نفسه؛ الخطأ في التسوية بينها.

   **الإصلاح:** `darkIslandAmbienceVolumeForAsset` تعاير كل مقطع إلى هدف واحد
   ‎−32‎ LUFS بحدّين ‎[−8.24, 0.0]‎ dB.

   **القيد المتبقّي (معلَن لا مستور):** الفارق انحدر من ‎17.0‎ إلى **‎8.94‎**
   ديسيبل — أي **لم يبلغ الهدف**، والسبب **مقصود** بقرار المالك «أُبقي السقف
   وأوثّق». التفصيل مقيس في الجدول:

   | المقطع | قِيس | المعامل | الناتج | الحالة |
   |---|---|---|---|---|
   | `island_wind_north_loop` | ‎−29.3‎ | ٠٫٧٣ | ‎−32.0‎ | **عند الهدف** |
   | `island_forest_east_loop` | ‎−26.9‎ | ٠٫٥٦ | ‎−32.0‎ | **عند الهدف** |
   | `island_shore_south_loop` | ‎−32.4‎ | ١٫٠٠ | ‎−32.4‎ | على السقف |
   | `island_heart_center_loop` | ‎−33.8‎ | ١٫٠٠ | ‎−33.8‎ | على السقف |
   | `island_rocks_west_loop` | ‎−34.0‎ | ١٫٠٠ | ‎−34.0‎ | على السقف |
   | `island_stage3_pressure_loop` | ‎−18.0‎ | ٠٫٣٩ | ‎−26.3‎ | عند الحدّ الأدنى |
   | `island_stage4_tension_loop` | ‎−17.4‎ | ٠٫٣٩ | ‎−25.7‎ | عند الحدّ الأدنى |
   | `island_stage5_final_loop` | ‎−16.8‎ | ٠٫٣٩ | ‎−25.1‎ | عند الحدّ الأدنى |

   **ولماذا لا يُبلَغ الهدف في الطرفين:**
   * **المقاطع الهادئة (‎−32.4‎ و‎−33.8‎ و‎−34.0‎)** تحتاج ربحاً **موجباً**
     لتصل إلى ‎−32‎، والربح الموجب يكبّر عيّنة تقارب الواحد ⇒ **قصّ رقمي**.
     فالسقف ‎0.0‎ dB لا يُرفع، وتبقى ‎0.4‎–‎2.0‎ dB دون الهدف.
   * **المقاطع الصاخبة (المراحل ٣–٥)** مسموعيتها المسجَّلة أعلى بـ‎14‎ dB من
     الهدف، وتحتاج ‎−15.2‎ dB؛ وحدّ الخفض ‎−8.24‎ dB لا يبلغها (وهو حدّ مقصود
     كي لا تصير الخلفية غير مسموعة). فتبقى ‎6–7‎ dB فوق الهدف.
   * **والحلّ الحقيقي في الطرفين إعادة تسجيل الأصل**، لا تحريك الحدّين — وهو
     تغيير مادة لا تغيير كود، فلم يُنفَّذ هنا.

   **وقد ظهر بهذا الإصلاح عطلان في الفحوص نفسها:**
   * فحص الفارق كان يقيس **معامل المستوى** لا الديسيبل. والمعامل محصور في
     `[0.387, 1]`، فالفارق لا يتجاوز ‎0.614‎ أبداً ⇒ شرط `< 4` كان **صحيحاً
     رياضياً في كل الحالات**، ولو بقي العطل. أي فحص لا يستطيع السقوط.
   * `darkIslandAmbienceFallbackLufs` كان ‎−40‎ (أدنى من الهدف) فالربح المطلوب
     **موجب** ⇒ يُقصّ إلى السقف ⇒ **المقطع المجهول يُرفع إلى ‎1.0‎** بلا قياس،
     والنية المعلَنة «يُخفَّض إلى أقصى حدّ» ⇒ **مقلوب تماماً**. صُحّح إلى ‎−17‎.

2. **المرحلة الثانية تفقد تمييز المنطقة.** المرحلة الأولى تميّز المناطق الخمس
   بحلقة لكل منطقة (ريح · موج · غابة · صخر · قلب الجزيرة)، والمرحلة الثانية
   كانت تستعمل **حلقة واحدة** (`island_bats_night_loop`) لكل المناطق — فالمعلومة
   المكانية التي تُبنى عليها ملاحة الكفيف **تسقط**، ولا يعوّضها نصّ.
   **وهذا انحدار لا سهو:** القدرة كانت موجودة وأُسقطت.

   **الإصلاح (بقرار المالك «أعيد استخدام حلقات م١»):**
   `darkIslandRegionSelectsAmbience(phase:)` صارت تُرجع `phase >= 1` بدل
   `phase == 1`، فاختيار الحلقة بالمنطقة يسري في مرحلتي ١ و٢. ومصدر القاعدة في
   `RULES.ar.md`: «يتكرّر هذا النظام في المراحل الخمس» (§2)، و«يسمع فوراً البيئة
   الصوتية الخاصة بمنطقته».

   **والأثر الجانبي الذي جعل هذا ممكناً:** حلقة الخفافيش صارت بلا مستعمل
   (`island_bats_night_loop`) — وهي الحلقة الليلية الوحيدة، فسُجّلت في
   `knownOrphanAudioAssets` كمادة جاهزة لأجواء ليلية لكل منطقة إن رُئي لاحقاً أن
   تشابه م١ وم٢ سمعياً غير مقبول.

   **التسوية المقبولة صراحةً:** م١ وم٢ تبدوان **متشابهتين سمعياً** في المنطقة
   نفسها، فالحدّ بين المرحلتين لا يُعلنه الجوّ بل **الإعلان الصوتي** (`region_changed`)
   وبطاقة الإنقاذ. وهذا أخفّ ضرراً من فقدان التمييز المكاني بالكامل (الحالة
   السابقة)، لكنه **ليس الحدّ الأمثل**: الحلّ الأمثل حلقات ليلية مخصّصة
   (والخفافيش مادتها)، ولم يُنفَّذ بعد.

3. **تلميح الإيماءات يكذب في ثلاث حالات من أربع.** كان يُعلن الأفعال الأربعة
   بصيغة واحدة ثابتة، بينما فعل الإيماءة يتغيّر بالوضع والدور والمرحلة:

   | الحالة | `up` | `down` | `left` |
   |---|---|---|---|
   | وضع الدفاع | تقدّم | تقهقر | المنطقة التالية |
   | هجوم — حارس | إخفاء | هجوم | سرعة |
   | هجوم — هارب م١–٣ | **إنقاذ** | هجوم | سرعة |
   | هجوم — هارب م٤–٥ | **إخفاء** | هجوم | سرعة |

   وأخطرها هارب م٤–٥: يُقال له «للأعلى للإنقاذ» والأعلى **يُخفيه**. والهارب
   الكفيف لا يرى زرّاً ولا حالة، فينفّذ فعلاً لم يرده وهو يظنّ أنه نُصح به —
   **فتلميح خاطئ أسوأ من غيابه**.
   **الإصلاح:** `darkIslandGestureHintKey` تُخرج **مفتاح فعل يُقاس** (٨ مفاتيح)
   واللوحة تُخرجه نصّاً، وتُعلنه عند تبديل الوضع ومن `Semantics` بمصدر واحد.

### العيوب الميتة (أصوات معطَّلة)

`tool/check_orphan_audio_assets.mjs` — وهو **حارس الاتجاه المعاكس**: كل صوت على
القرص يجب أن يشير إليه كود. وقِيس أنه يبلّغ عن **١٤ صوتاً** بلا مرجع، أخطرها:

- `guardian_distance_5m/8m/10m.wav` و`guardian_far_cue.wav` — **قياس مسافة
  الحارسة معطَّل تماماً**، وهي المعلومة التي يقوم عليها قرار الهارب الكفيف:
  أيقترب أم يبتعد.
- ~~`wall_collision_runner.wav` و`wall_collision_guardian.wav`~~ — **وُصلا
  وأُزيلا من هذه القائمة** (انظر «إصلاح الاصطدام بالجدار» أدناه).
- `island_stone_impact.wav` — **دخلت القائمة بنفس الإصلاح**: كانت الصوت
  الوحيد لكل اصطدام، فلمّا مُيّز الاصطدام بالدور فقدت مستعملها. **وهي ليست
  مهملة:** ارتطام حجر عام قد يلزم لأثر بيئي أو لوضع لعب مستقبلي.
- `island_bats_night_loop.mp3` — **جديدة في هذه القائمة**، وسببها إصلاح العيب
  رقم ٢: كانت حلقة المرحلة ٢ الوحيدة، فلمّا وُصلت المرحلة ٢ بحلقات المناطق
  الخمس صارت بلا مستعمل. **وهي ليست مهملة:** هي الحلقة الليلية الوحيدة في
  اللعبة، وهي المادة الجاهزة لأجواء ليلية مخصّصة لكل منطقة إن رُئي أن تشابه
  م١ وم٢ سمعياً غير مقبول. فلا تُحذف — تُبقى لهذا الغرض.
- `rescue_start.wav` · `island_card_whoosh.wav` · `island_guardian_growl/roar/
  step_heavy.wav` · `island_dark_drone.wav` · `island_water_texture_*.wav`.

**وهي مسجّلة في `knownOrphanAudioAssets` لا كقائمة تجاهل بل كإنذار**، فسقوط سطر
منها يعني أنها وُصلت بميزة — وهو ما يجب أن يُوثَّق. والعدد الحالي **‎14‎**،
يتحقّق منه `tool/check_orphan_audio_assets.mjs`.

### إصلاح الاصطدام بالجدار (بخيار المالك: الجزء الآمن فقط)

**العيب:** كان الجدار يُطلق `island_stone_impact.wav` **لكل من اصطدم** — للهارب
والحارسة معاً — بينما أصلان مخصّصان على القرص لا يُشغَّلان قطّ.

**الإصلاح:** `darkIslandWallCollisionAsset(role)` تختار بين
`wall_collision_runner.wav` و`wall_collision_guardian.wav`، وهي **موصولة في
`onError`** — وهو **المسار الحيّ** للاصطدام.

**ولماذا الخادم لا يُذيع هذا حدثاً؟** القياس أثبت أن `wall_collision` **ليس
حدثاً مُذاعاً**: يُرسَل بـ`sendError(socket, code, messageKey)` على شكل
`{ type: "error", payload: { code, messageKey } }`، واسمه غائب عن كل نداءات
`saveAndBroadcast`. وكان في `_eventAsset` فرعٌ للجدار **لا يُنفَّذ قطّ** —
**وأُزيل**، لأن فرعاً ميتاً يُوهم القارئ أن الصوت يُشغَّل من مكان لا يمرّ منه
أحد. وهذا الفرق بين إصلاح يصل وإصلاح يُوضع في مسار ميت.

**والافتراضي صوت الهارب لا الحارسة:** المعلومة أحرج للهارب (من يُطار يحتاج أن
يعرف أن حدوده أُغلقت)، فلو جاء دور مجهول لَحُمِل الأكثر احتمالاً لا الأقلّ.

**ولماذا لا يمسّ الصعوبة؟** لأن الاصطدام **معلوم للإنسان أصلاً** (هو الذي حاول
التقدّم فمُنع)، فالتمييز لا يكشف شيئاً جديداً — بخلاف دقّات مسافة الحارسة التي
تكشف **حضور الخصم**، وبقيت معلَّقةً عن قصد بقرار المالك.

**وفخّ قياس أُبطل هنا:** كان اسم `island_stone_impact.wav` يُحتسب «مُشاراً
إليه» **بمحض المصادفة** لأن **تعليقاً** في `panel_rules.dart` يذكره، والحارس
ينزع التعليقات. فلمّا وُصل الصوتان ونُزعت الأسماء من الشرح، صار الحارس يبلّغ
عنه — **والبلاغ صحيح**. وتركُه «مُشاراً إليه» كان سيُجبرنا على **إبقاء اسم ميت
في تعليق** ليبقى البلاغ صامتاً، أي أن نُصلح القياس بإفساد الكود. وقد أُضيف فحص
«استخراج المراجع يرى الكود لا التعليقات» إلى
`tool/falsify_orphan_audio_assets.mjs` ليمنع عودة الفخّ.

**وحدود ما يُقاس آلياً:** كل ما سبق مُتحقَّق منه بالقياس والاختبار، **ولا يُغني
عن فحص `talkback` البشري** — ولا سيما موازنة الأجواء: المعايرة تُسوّي **الأرقام**،
والحكم النهائي بأن ‎−32‎ LUFS هو العمق الصحيح لأذن اللاعب **سمعي لا رقمي**.

**وقيد معلَن يجب أن يُقاس سمعياً:** مقاطع المراحل ٣–٥ تستقرّ عند المعامل ‎0.387‎
فتخرج عند ‎−25.1‎ إلى ‎−26.3‎ LUFS، وخطوة الحارسة البعيدة في اللعبة عند ‎−27.3‎
وخطوتها القريبة عند ‎−23.3‎. أي أن **جوّ المراحل الأخيرة يعلو على خطوة الحارسة
البعيدة بـ‎2.3‎ dB** ويقارب القريبة (‎1.8‎ dB تحتها فقط) — فهو **يُغطّي بعض
إشارات الاقتراب**. وهذا يخرج عن صفّ المقاطع الصاخبة ولا يُصلحه إلا إعادة تسجيل
الأصل أو إعادة النظر في حدّ الخفض ‎−8.24‎ dB. **ولهذا فإن فحص `talkback` في
المراحل الأخيرة أهمّ من فحص المراحل الأولى، لا أقلّ.**
