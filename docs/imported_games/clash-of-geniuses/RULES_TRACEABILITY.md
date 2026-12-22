# خريطة تتبع قواعد لعبة صراع العباقرة (RULES_TRACEABILITY.md)

تتبع وتكامل القواعد المنصوص عليها في [RULES.ar.md](RULES.ar.md) مع منطق الـ
Worker واختباراته وواجهات Flutter.

> **حالة الخريطة (محدَّثة ٢٠٢٦-١٠-٠٦):** كانت الخريطة تشير إلى أسماء اختبارات
> **غير موجودة** (`correct_answer_scores_point`، `illegal_answer_rejected`،
> `non_member_is_rejected` الوهمي، …) وإلى قواعد لا تطابق الكود (لا ذكر
> للإقصاء). وقد صُحّحت لتشير إلى الاختبارات الفعلية في
> `agora_token_worker/test/imported_games/clash-of-geniuses/game_rules_test.mjs`
> (٣٣ اختباراً، كلها ناجحة).

| معرف القاعدة | نص القاعدة في RULES.ar.md | رسالة العميل / الخادم | دالة Worker وحالتها | سيناريو الاختبار |
| :--- | :--- | :--- | :--- | :--- |
| R-JOIN-01 | انضمام العضو إلى الطاولة واستلام لقطة الحالة الأولية | join / snapshot | `handleJoin` في `ClashOfGeniusesMatchObject` | member_can_join |
| R-AUTH-02 | رفض غير الأعضاء وحماية أمن الغرفة | error: `room_membership_required` | `handleGameRoute` في `route.js` | non_member_is_rejected |
| R-AUTH-02b | رفض الاتصال غير المصادَق عليه | error: `unauthenticated` | `verifyFirebaseUser` + `route.js` | unauthenticated_is_rejected |
| R-AUTH-02c | **عدم الثقة بمعرّف مالك قادم من العميل** | — | `route.js` (حُذف قراءة `?ownerId`) | client_supplied_owner_id_is_ignored |
| R-AUTH-02d | **قائمة أعضاء فارغة (فشل قراءة) لا تُرقّي أحداً إلى مالك** | — | `route.js` (الشرط `=== 1` لا `<= 1`) | empty_member_list_does_not_grant_ownership |
| R-START-03 | مالك الغرفة (أو مدير المباريات) يبدأ المباراة ويحدد المجال وعدد الأسئلة والمهلة | start_game / game_started | `handleStartGame` | owner_can_start_match |
| R-START-03b | **غير المالك لا يبدأ المباراة** | error: `owner_only_can_start` | `handleStartGame` | non_owner_cannot_start_match |
| R-START-03c | **إعادة بدء المباراة أثناء الجريان مع تبديل المجال** | start_game | `handleStartGame` (يُصفّر `paused`/`answers`/`roundState`) | owner_can_restart_match_while_in_progress_and_switch_category |
| R-START-03d | بدء «تحدي اللغات» مع لغة هدف محددة | start_game `targetLanguage` | `getEffectiveQuestionLanguage` | owner_can_start_languages_category_with_target_language |
| R-START-03e | دعم مجال «علم النفس والعلوم السلوكية» (٢٠٠٠ سؤال بـ ٤ لغات × ٥٠٠ لكل مستوى) وتحميل Static Assets | start_game `category: 'psychology'` | `loadQuestionBank` / `CATEGORY_IDS` | psychology_category_has_2000_balanced_questions_in_all_4_languages_and_works_via_assets_or_node |
| R-ROUND-04 | طرح سؤال جديد مع 3 خيارات و5 ثوانٍ لقراءة السؤال قبل بدء مؤقت الجولة | new_round | `startRound` (`READING_SECONDS = 5`) | rounds_add_five_seconds_reading_phase_before_answer_timer |
| R-ANSWER-05 | إرسال إجابة قانونية من الخيارات الثلاثة وحفظها سراً | submit_answer / answer_submitted | `handleSubmitAnswer` | legal_answer_submitted |
| R-ANSWER-06 | رفض الإجابات غير الصالحة أو المكررة أو بعد انتهاء الوقت | error: `illegal_answer_rejected` | `handleSubmitAnswer` + `submitAnswerInternal` | illegal_answer_rejected |
| R-SCORE-07 | **الإجابة الصحيحة لا تُنقص رصيد البقاء** | round_result | `evaluateRound` | correct_answer_keeps_survival_score |
| R-SCORE-07b | **الإجابة الخاطئة تُنقص نقطة بقاء واحدة** | round_result | `evaluateRound` | wrong_answer_costs_one_survival_point |
| R-ELIM-07c | **بلوغ الصفر يُقصي اللاعب ويبثّ `player_eliminated`** | player_eliminated | `evaluateRound` | reaching_zero_eliminates_player_and_broadcasts_event |
| R-TIMEOUT-08 | انتهاء وقت السؤال وتقييم الإجابات تلقائياً | round_result | `alarm` / `triggerRoundTimeout` / `evaluateRound` | round_timeout_evaluates_answers |
| R-TIMEOUT-08b | **لا يُقيَّم الدور مرتين** (لا خصم مزدوج) | — | حارس `roundState !== 'answering'` في `evaluateRound` | round_is_not_evaluated_twice |
| R-TIMEOUT-08c | **المتصل الغائب لا يُعطّل الجولة** (تُحسم بإجابة الحاضرين) | — | `waitingForIds` / `maybeEvaluateEarly` / `webSocketClose` | disconnected_player_does_not_stall_the_round |
| R-REMOVE-08d | **العضو المطرود أو المغادر يُنزع من المباراة فوراً فلا يُنتظَر** | remove_player / player_removed | `handleRemovePlayer` | owner_can_remove_member_and_round_resolves_without_them |
| R-REMOVE-08e | بثّ `player_removed` ولقطة محدَّثة عند الإزالة (وحذف رصيد المُزال) | player_removed / snapshot | `handleRemovePlayer` | removing_a_member_broadcasts_player_removed |
| R-REMOVE-19 | رفض إزالة لاعبٍ لاعباً آخر — المالك (أو مدير المباريات) وحده | error: `owner_only` | `handleRemovePlayer` | non_owner_cannot_remove_another_member |
| R-REMOVE-19b | لكل أحد أن يُزيل نفسه (انسحاب طوعي) | remove_player | `handleRemovePlayer` | member_can_remove_itself |
| R-REMOVE-19c | طلب إزالة بلا معرّف يُرفض | error: `missing_ids` | `handleRemovePlayer` | removing_a_member_without_id_is_rejected |
| R-REMOVE-19d | إزالة عضو ليس في المباراة لا تُنتج خطأً (عملية ترميمية) | — | `handleRemovePlayer` | removing_a_non_player_is_silent |
| R-REMOVE-20 | **إزالة آخر لاعب تُعيد المباراة إلى الانتظار** (لا فائز بلا متسابقين) | game_stopped / snapshot | `handleRemovePlayer` + `resetMatchToWaiting` | removing_the_last_player_returns_match_to_waiting |
| R-REMOVE-20b | **إزالة لاعب تُبقي الباقي وحده فائزاً** | match_won | `handleRemovePlayer` + `checkMatchFinished` | removing_a_member_leaves_the_sole_survivor_as_winner |
| R-PAUSE-09 | إيقاف اللعبة مؤقتاً واستئنافها من المالك | pause_game / resume_game / game_paused / game_resumed | `handlePauseGame` و `handleResumeGame` | owner_can_pause_and_resume |
| R-PAUSE-09b | **لا تُقبل إجابة أثناء الإيقاف المؤقت** | error: `game_paused` | `handleSubmitAnswer` | answers_are_rejected_while_paused |
| R-PAUSE-09c | **الاستئناف يعيد تسليح منبّه الجولة بالوقت المتبقي** | — | `handleResumeGame` + `alarm()` | resume_rearms_round_alarm_with_remaining_time |
| R-PAUSE-09d | **علم `paused` يُصفَّر عند بدء مباراة أو إيقافها** | — | `handleStartGame` و `checkMatchFinished` | pause_flag_is_cleared_when_match_starts_or_stops |
| R-STOP-10 | إيقاف المباراة بالكامل وإنهاؤها من المالك مع تصفير الحالة | stop_game / game_stopped | `handleStopGame` ← `resetMatchToWaiting` (مستخرجة ليستعملها `handleRemovePlayer` أيضاً) | owner_can_pause_and_resume |
| R-LIVES-07d | **تناسب الأرواح (10→4، 15→5، 20→6، 25→7، 30→8) وفرصة العودة بعد 4 إجابات صحيحة** | snapshot / round_result (`comebacks`, `streaks`, `startingLives`) | `startingLivesForQuestionCount` و`evaluateRound` | scaled_lives_and_four_streak_comeback |
| R-FINISH-11 | انتهاء المباراة وإعلان الفائز وبثّ `match_won` | match_won | `checkMatchFinished` | match_finishes_with_winner |
| R-FINISH-11b | **منع التعادل والدخول في جولات الحسم المفتوحة مع تعطيل العودة** | round_result (`isDeciderRound`, `deciderStarted`, `deciderClashSurvived`) | `shouldFinishMatch` و`startRound` و`evaluateRound` | tied_configured_rounds_enter_decider_until_sole_winner و decider_disables_comeback_and_prevents_tie_past_100_questions |
| R-REPLACE-12 | مالك الغرفة يستبدل لاعباً بعضو بديل | replace_player / player_replaced | `handleReplacePlayer` | owner_can_replace_player |
| R-REPLACE-13 | اللاعب البديل يرث المقعد والنقاط المسجلة | player_replaced / snapshot | `handleReplacePlayer` | replacement_inherits_authoritative_state |
| R-REPLACE-13b | **البديل يرث حالة الإقصاء** (كان يفقدها فيعود حيًّا برصيد صفر) | — | `handleReplacePlayer` | replacement_inherits_eliminated_flag |
| R-REPLACE-14 | رفض استبدال لاعب بمتفرج أو عضو نشط بالمباراة | error: `replacement_rejects_spectator_or_active_member` | `handleReplacePlayer` | replacement_rejects_spectator_or_active_member |
| R-REPLACE-15 | رفض الاستبدال أثناء مرحلة كشف النتيجة أو بعد النهاية | error: `replacement_rejects_unsafe_transition` | `handleReplacePlayer` (`status === 'finished'` أو `roundState === 'revealed'`) | replacement_rejects_unsafe_transition و replacement_rejected_while_round_result_is_revealed |
| R-BOT-16 | إضافة بوت وحذف بوت وإرسال إجابة بنسبة الدقة المحددة | add_bot / remove_bot / bot_added / bot_removed | `handleAddBot` و `scheduleBotsAnswers` | bot_can_be_added_and_makes_move |
| R-BOT-16b | **البوتات مقفلة أثناء مباراة جارية** | error: `bots_locked_during_match` | `handleAddBot` و `handleRemoveBot` | bots_are_locked_while_match_is_running |
| R-SHUFFLE-17 | خلط الخيارات خلطاً عدلاً (Fisher–Yates) | — | `shuffleIndices` / `prepareShuffledQuestion` | option_shuffle_is_a_fair_permutation |
| R-BANK-18 | بنك الأسئلة صالح للاستعمال (٣ خيارات + مؤشر صحيح في المدى) | — | `getQuestionBank` / `QUESTION_BANK` | question_bank_is_usable |
| R-TEAM-21 | اشتراط 4 متسابقين وصحة `teammateId` لبدء وضع الفرق 2 ضد 2 | start_game / error: `team_requires_four_contestants`, `invalid_team_setup` | `handleStartGame` و `createCogTeams` | teams_requires_four_players_and_valid_teammate |
| R-TEAM-22 | **التناوب المتقاطع (`A1×B1 → A2×B2 → A1×B2 → A2×B1`) وعزل الأسئلة عن المنتظرَين** | new_round / snapshot (`isTurnActive`, `question: null`) / error: `not_your_turn` | `activePairForCogRound` و `startRound` و `sendSnapshot` و `handleSubmitAnswer` | teams_cross_rotation_and_hides_questions_from_bench_teammates |
| R-TEAM-23 | **أرواح الفريق وسلسلة العودة الجماعية (4 صحيحات = +1) وجولات الحسم بلا تعادل للفرق** | round_result / match_won (`winnerTeamId`) | `evaluateTeamRound` و `shouldFinishMatch` و `checkMatchFinished` | teams_shared_lives_four_streak_comeback_and_decider_no_tie |
| R-TEAM-24 | **دعم البوتات وإزالة/استبدال عضو في وضع الفرق دون تعليق الدور** | start_game / remove_player / replace_player | `scheduleBotsAnswers` و `applyMemberRemoval` و `handleReplacePlayer` | teams_with_bots_and_member_removal_or_replacement |

## اختبارات عميل Flutter

في `test/imported_games/clash-of-geniuses/`:

| الملف | ما يحرسه |
| :--- | :--- |
| `game_panel_test.dart` | اللوحة لا تعرض شيئاً قبل بدء المباراة |
| `cog_fixes_test.dart` | تراجع إعادة الاتصال · تعيين أخطاء الخادم الموحّد · جهات الإيماءات الأربع + خمول الطبقة · **استعادة الإجابة المسجّلة من اللقطة فتُقفل الخيارات** · الإعلان عبر قناة النطق |
