# تقرير جاهزية clash-of-geniuses قبل النشر

الوضع: اختبارات محلية منفذة.

## بوابة الجودة

- رسائل العميل إلى الخادم: join, start_game, submit_answer, pause_game, resume_game, stop_game, add_bot, remove_bot, replace_player, remove_player
- رسائل الخادم إلى العميل: snapshot, game_started, game_stopped, new_round, answer_submitted, round_result, player_eliminated, player_removed, game_paused, game_resumed, match_won, player_replaced, bot_added, bot_removed, error
- السيناريوهات المطلوبة: member_can_join, non_member_is_rejected, unauthenticated_is_rejected, client_supplied_owner_id_is_ignored, empty_member_list_does_not_grant_ownership, owner_can_start_match, non_owner_cannot_start_match, legal_answer_submitted, illegal_answer_rejected, correct_answer_keeps_survival_score, wrong_answer_costs_one_survival_point, reaching_zero_eliminates_player_and_broadcasts_event, round_timeout_evaluates_answers, round_is_not_evaluated_twice, disconnected_player_does_not_stall_the_round, owner_can_pause_and_resume, answers_are_rejected_while_paused, resume_rearms_round_alarm_with_remaining_time, pause_flag_is_cleared_when_match_starts_or_stops, match_finishes_with_winner, tie_has_no_winner, owner_can_replace_player, replacement_inherits_authoritative_state, replacement_inherits_eliminated_flag, replacement_rejects_spectator_or_active_member, replacement_rejects_unsafe_transition, replacement_rejected_while_round_result_is_revealed, bot_can_be_added_and_makes_move, bots_are_locked_while_match_is_running, owner_can_start_languages_category_with_target_language, owner_can_restart_match_while_in_progress_and_switch_category, option_shuffle_is_a_fair_permutation, question_bank_is_usable, owner_can_remove_member_and_round_resolves_without_them, removing_a_member_broadcasts_player_removed, non_owner_cannot_remove_another_member, member_can_remove_itself, removing_a_member_without_id_is_rejected, removing_a_non_player_is_silent, removing_the_last_player_returns_match_to_waiting, removing_a_member_leaves_the_sole_survivor_as_winner
- فحص Semantics الثابت: passed
- فحص التكامل التنفيذي: passed
- فحص القوالب الشكلية: passed
- تسجيل أصول الصوت في pubspec.yaml: تم التحقق من assets/audio/games/clash-of-geniuses/.
- إجراءات الغرفة: lib/src/features/games/imported/clash-of-geniuses/room_actions.dart، وتتطلب كيفية اللعب وبدء اللعبة.
- خطّافات التكامل: ensureConnection · events · announcementFor · liveStatus · isPlayingMatch · disposeForRoom · showGameHowToPlay · showGameStartGame · showGameAddBot · botParticipants · bannedBots · banBot · unbanBot · kickBot · handleMemberRemoved · handleVoluntaryLeave · setMemberSpectator · transferOwnership · stopGame · pauseGame · resumeGame · roomIcon
- صوت بدء اللعبة: يجب أن يصل حدث game_started وتستعمل اللوحة AppSound.gameStarted.

## حالة الأوامر المحلية

- [x] flutter analyze --no-pub
- [x] flutter test test/imported_games/clash-of-geniuses
- [x] node --check agora_token_worker/src/imported_games/clash-of-geniuses/match.js
- [x] node --check agora_token_worker/src/imported_games/clash-of-geniuses/route.js
- [x] npm run test:imported-games -- --id clash-of-geniuses

## فحوص بشرية لازمة قبل النشر

- [ ] two_accounts
- [ ] talkback
- [ ] legal_and_illegal_moves
- [ ] connection_loss_and_restore

> لا ينشر هذا الفاحص Worker أو Firebase أو Play. لا تنفّذ النشر إلا بعد نجاح الأوامر والفحوص البشرية أعلاه.

## أمر النشر الصحيح

```bash
cd agora_token_worker
npx wrangler deploy --config wrangler.toml
```

> لا يوجد إعداد wrangler مُظلِّل في أي مسار أعلى، فـ`npx wrangler deploy` من داخل مجلد العامل تنشر العامل الصحيح. وتمرير `--config` صراحةً يبقى الأفضل لأنه يمنع أي التباس لو أُضيف إعداد آخر مستقبلاً.

