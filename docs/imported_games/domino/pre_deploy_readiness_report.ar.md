# تقرير جاهزية domino قبل النشر

الوضع: اختبارات محلية منفذة.

## بوابة الجودة

- رسائل العميل إلى الخادم: join, start_game, stop_game, pause_game, resume_game, add_bot, remove_bot, ban_bot, unban_bot, move, replace_player, remove_player, set_spectator, transfer_ownership
- رسائل الخادم إلى العميل: snapshot, event, game_started, game_stopped, game_paused, game_resumed, bot_added, bot_removed, bot_room_banned, bot_room_unbanned, player_replaced, player_removed, ownership_transferred, error
- السيناريوهات المطلوبة: member_can_join, non_member_is_rejected, owner_can_start_game, game_manager_can_start_game, non_owner_start_is_rejected, start_requires_two_players, invalid_target_score_is_rejected, three_player_mode_deals_nine_tiles, three_player_mode_required_when_three_players, out_of_turn_move_is_rejected, legal_move_changes_state, side_is_required_when_both_ends_match, illegal_move_is_rejected, round_can_finish, duplicate_move_is_rejected, unknown_message_is_rejected, spectator_cannot_move, draw_rules_allow_drawing_when_blocked, draw_without_draw_rules_is_rejected, blocked_round_awards_lowest_hand, blocked_round_without_scoring_awards_nothing, target_score_ends_match, bot_plays_its_turn, snapshot_hand_is_personal, owner_can_replace_player, replacement_inherits_authoritative_state, replacement_rejects_spectator_or_active_member, replacement_rejects_unsafe_transition
- فحص Semantics الثابت: passed
- فحص التكامل التنفيذي: passed
- فحص القوالب الشكلية: passed
- تسجيل أصول الصوت في pubspec.yaml: تم التحقق من assets/audio/games/domino/.
- إجراءات الغرفة: lib/src/features/games/imported/domino/room_actions.dart، وتتطلب كيفية اللعب وبدء اللعبة.
- خطّافات التكامل: ensureConnection · events · announcementFor · liveStatus · isPlayingMatch · disposeForRoom · showGameHowToPlay · showGameStartGame · showGameAddBot · botParticipants · bannedBots · banBot · unbanBot · kickBot · handleMemberRemoved · handleVoluntaryLeave · setMemberSpectator · transferOwnership · stopGame · pauseGame · resumeGame · roomIcon · wrapControls
- صوت بدء اللعبة: يجب أن يصل حدث game_started وتستعمل اللوحة AppSound.gameStarted.

## حالة الأوامر المحلية

- [x] flutter analyze --no-pub
- [x] flutter test test/imported_games/domino
- [x] node --check agora_token_worker/src/imported_games/domino/match.js
- [x] node --check agora_token_worker/src/imported_games/domino/route.js
- [x] npm run test:imported-games -- --id domino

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

