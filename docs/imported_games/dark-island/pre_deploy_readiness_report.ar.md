# تقرير جاهزية dark-island قبل النشر

الوضع: اختبارات محلية منفذة.

## بوابة الجودة

- رسائل العميل إلى الخادم: join, start, add_bot, kick_bot, ban_bot, unban_bot, replace_player, move, use_card, query_guardian, query_runners, query_effect_time, claim_encounter, jump_from_plane, claim_airdrop
- رسائل الخادم إلى العميل: snapshot, event, error
- السيناريوهات المطلوبة: member_can_join, pending_member_cannot_move_before_start, owner_selects_exactly_one_guardian, non_owner_cannot_start, non_member_is_rejected, spectator_cannot_move, legal_move_changes_state, wall_collision_is_rejected, region_transition_is_ordered, guardian_query_returns_runner_view, runner_query_returns_guardian_view, hidden_guardian_query_returns_hidden, attack_requires_same_region_direction_and_range, friendly_fire_is_rejected, one_attack_is_locked_at_a_time, out_of_cards_is_rejected, rescue_moves_runner_to_safe_region, self_rescue_is_rejected, engagement_disables_defense, speed_expires_after_two_minutes, invisibility_expires_after_one_minute, phase_transition_preserves_damage, guardian_defeated_advances_phase, all_runners_defeated_ends_match, unknown_message_is_rejected, duplicate_request_is_rejected, connection_restore_returns_snapshot, owner_can_add_bot, bot_locale_and_difficulty_are_persisted, bot_can_be_guardian_or_runner, unadded_bot_is_not_selectable
- فحص Semantics الثابت: passed
- فحص التكامل التنفيذي: passed
- فحص القوالب الشكلية: passed
- تسجيل أصول الصوت في pubspec.yaml: تم التحقق من assets/audio/games/dark-island/.
- إجراءات الغرفة: lib/src/features/games/imported/dark-island/room_actions.dart، وتتطلب كيفية اللعب وبدء اللعبة.
- خطّافات التكامل: ensureConnection · events · announcementFor · liveStatus · isPlayingMatch · disposeForRoom · showGameHowToPlay · showGameStartGame · showGameAddBot · botParticipants · bannedBots · banBot · unbanBot · kickBot · handleMemberRemoved · handleVoluntaryLeave · setMemberSpectator · transferOwnership · stopGame · pauseGame · resumeGame · roomIcon
- صوت بدء اللعبة: يجب أن يصل حدث game_started وتستعمل اللوحة AppSound.gameStarted.

## حالة الأوامر المحلية

- [x] flutter analyze --no-pub
- [x] flutter test test/imported_games/dark-island
- [x] node --check agora_token_worker/src/imported_games/dark-island/match.js
- [x] node --check agora_token_worker/src/imported_games/dark-island/route.js
- [x] npm run test:imported-games -- --id dark-island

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

