# خريطة تتبع قواعد الدومينو — RULES.ar.md

كل قاعدة في `RULES.ar.md` مرتبطة هنا بتنفيذها في Worker، وبرسالة البروتوكول
التي تحملها، وباختبار فعلي في `tests/game_rules_test.mjs` أو
`tests/game_panel_test.dart`. ولا صفّ بلا تنفيذ واختبار معاً: قاعدةٌ بلا
اختبار دعوى، واختبارٌ بلا قاعدة عبث.

| المعرّف | القاعدة في RULES.ar.md | التنفيذ في worker/match.js | رسالة البروتوكول | اختبار Worker | اختبار Flutter |
|---|---|---|---|---|---|
| R-1 | لاعبان إلى ثلاثة، والبوت لاعب كامل، والمتفرّج لا يلعب | `start_game` يبني التشكيل من الجلسات والبوتات ويرفض `not_enough_players` و`too_many_players`؛ `handleMove` يرفض المتفرّج؛ و`route.js` يرفض غير العضو قبل أي مقبس | `start_game` · `error` · `move` · `join` | `start_requires_two_players` · `spectator_cannot_move` · `bot_plays_its_turn` · `member_can_join` · `non_member_is_rejected` | `المتفرّج لا يرسل حركة` |
| R-2 | البدء لمالك الغرفة أو مدير المباريات | `refreshGamePermissions` ثم فحص `canManageGame` في `start_game` | `start_game` · `error:forbidden` | `owner_can_start_game` · `game_manager_can_start_game` · `non_owner_start_is_rejected` | `إعدادات البدء تُرسل إلى الخادم` |
| R-3 | إعدادات البدء ٥..١٠٠٠ والوضع الثلاثي وقواعد التوزيع | `normalizeStartSettings` ترفض خارج المدى وتجبر `startMethod:zero` لاثنين | `start_game` · `error:invalid_target_score` | `invalid_target_score_is_rejected` · `normalizeStartSettings يجبر البداية ٠-٠` · `three_player_mode_required_when_three_players` | `المدى المسموح ٥..١٠٠٠` · `الوضع الثلاثي يصل في الحمولة` |
| R-4 | ٧ قطع لاثنين (طاولة فارغة ومخزون ١٤) و٩ لثلاثة (بداية ٠-٠ أو دوبل ٠-٠..٦-٦) بلا تكرار | `buildTileSet` · `shuffleTiles` · `dealRound` | `game_started` · `snapshot` | `dealRound يوزّع ٧ لاثنين (مخزون ١٤ وطاولة فارغة) و٩ لثلاثة` · `three_player_random_start_covers_zero_to_six_doubles` · `dealRound لا يكرّر قطعة` · `three_player_mode_deals_nine_tiles` | — |
| R-5 | اللعب على طرف، والجهة واجبة عند تطابق الطرفين، والحركة المكررة تُرفض | `playableSides` · `applyPlay` مع `side_required` و`illegal_move` و`out_of_turn`؛ و`handleMessage` يرفض ما ليس أمراً معروفاً بـ`unknown_message` | `move` · `event:tile_played` · `error` | `legal_move_changes_state` · `empty_table_accepts_any_tile_and_does_not_ask_for_side` · `side_is_required_when_both_ends_match` · `illegal_move_is_rejected` · `out_of_turn_move_is_rejected` · `duplicate_move_is_rejected` · `unknown_message_is_rejected` | `الطرفان المتساويان يعطيان جهتين` · `الطاولة الفارغة تقبل أي قطعة بجهة واحدة` |
| R-6 | السحب بقواعد التوزيع، والسحب الفاشل لا يمرّر، والتمرير أمر منفصل، والقطعة المسحوبة خاصة بصاحبها | `applyDraw` (`you_drew` للساحب وحده) · `applyPass` مع `draw_not_allowed` و`boneyard_empty` و`must_play` | `move` · `event:tile_drawn` · `event:passed` | `draw_rules_allow_drawing_when_blocked` · `draw_without_draw_rules_is_rejected` · `failed_draw_with_empty_boneyard_changes_nothing_and_does_not_pass` · `drawn_tile_is_private_to_the_drawer` · `three_player_pass_when_no_tile_and_no_draw` | `السحب الفاشل ينطق السبب ولا يرسل شيئاً` · `القطعة المسحوبة تُنطق لصاحبها` |
| R-7 | نظام العقوبة: النقاط تُضاف على اللاعب، ومن يبلغ الحدّ يخسر، وتعادل الحدّ جولة إضافية | `finishRound` · `matchVerdict` · `blockedWinner` · `pipTotal` · `THREE_PLAYER_LOWEST_TIE_EXTRA_ROUND` | `event:round_finished` · `event:match_won` · `event:tie_round` | `round_can_finish` · `blocked_round_awards_lowest_hand` · `blocked_round_without_scoring_awards_nothing` · `target_score_ends_match` · `penalty_out_adds_loser_pips_and_winner_gets_zero` · `block_scoring_on_gives_others_their_pips_and_off_gives_nothing` · `limit_tie_between_two_players_plays_extra_round` · `higher_score_loses_when_two_reach_limit_in_three_player` · `three_player_first_to_limit_loses_and_lowest_wins` · `three_player_lowest_tie_is_isolated_extra_round` | `نتيجة المباراة مقترنة بالهوية` · `نتيجة الجولة تذكر ما أُضيف على اللاعبين` |
| R-8 | الثنائي: بادئ عشوائي ثم فائز الجولة السابقة؛ الثلاثي: إزاحة | `chooseStarter` · `dealNextRound` | `event:round_started` | `round_can_finish` · `two_player_round_two_starts_with_previous_winner_and_empty_table` · `two_player_first_round_starter_is_random` | — |
| R-9 | الحالة تبقى بعد انقطاع المقبس | `restore` / `persist` في `state.storage` بمفتاح `domino_state`، و`_permanentlyClosed` في العميل | `join` · `snapshot` | `member_can_join` · `snapshot_hand_is_personal` | — |
| R-10 | الإيماءات بإصبعين والقراءة بإصبع واحد | `GamePanel._onSwipe` و`_announceTurn` و`_announceTable` و`_draw` و`_pass` | `move` (سحب/تمرير) | — | `القطع تُعرض كأزرار` · `وسم القطعة عقدة واحدة` · `طرفا الطاولة يُقرآن` |
| R-11 | استبدال لاعب داخل المباراة: المقعد واليد والنقاط تنتقل، والمتفرّج والمباراة المنتهية يُرفضان | `replace_player` مع حرّاسه في `match.js` ثم `transferSeat` | `replace_player` · `event:player_replaced` · `error` | `owner_can_replace_player` · `replacement_inherits_authoritative_state` · `replacement_rejects_spectator_or_active_member` · `replacement_rejects_unsafe_transition` | — |

## ما لا يغطّيه الاختبار الآلي

الفحوص الأربعة اليدوية المعلنة في `qualityGate.requiredManualChecks` تبقى على
الجهاز: حسابان في غرفة واحدة، وTalkBack، وحركة قانونية وأخرى غير قانونية على
شبكة حقيقية، وفقد الاتصال ثم استعادته. والاختبار الآلي يشهد للشكل والمنطق، لا
لتجربة الصوت واللمس.

| R-BOT | البوتات الـ ٨٠ الموحّدة (stop_game) | game_bots.js / match.js | stop_game | universal_bots_contract_test |

| R-BOT | البوتات الـ ٨٠ الموحّدة (pause_game) | game_bots.js / match.js | pause_game | universal_bots_contract_test |

| R-BOT | البوتات الـ ٨٠ الموحّدة (resume_game) | game_bots.js / match.js | resume_game | universal_bots_contract_test |

| R-BOT | البوتات الـ ٨٠ الموحّدة (add_bot) | game_bots.js / match.js | add_bot | universal_bots_contract_test |

| R-BOT | البوتات الـ ٨٠ الموحّدة (remove_bot) | game_bots.js / match.js | remove_bot | universal_bots_contract_test |

| R-BOT | البوتات الـ ٨٠ الموحّدة (ban_bot) | game_bots.js / match.js | ban_bot | universal_bots_contract_test |

| R-BOT | البوتات الـ ٨٠ الموحّدة (unban_bot) | game_bots.js / match.js | unban_bot | universal_bots_contract_test |

| R-BOT | البوتات الـ ٨٠ الموحّدة (remove_player) | game_bots.js / match.js | remove_player | universal_bots_contract_test |

| R-BOT | البوتات الـ ٨٠ الموحّدة (set_spectator) | game_bots.js / match.js | set_spectator | universal_bots_contract_test |

| R-BOT | البوتات الـ ٨٠ الموحّدة (transfer_ownership) | game_bots.js / match.js | transfer_ownership | universal_bots_contract_test |

| R-BOT | البوتات الـ ٨٠ الموحّدة (game_stopped) | game_bots.js / match.js | game_stopped | universal_bots_contract_test |

| R-BOT | البوتات الـ ٨٠ الموحّدة (game_paused) | game_bots.js / match.js | game_paused | universal_bots_contract_test |

| R-BOT | البوتات الـ ٨٠ الموحّدة (game_resumed) | game_bots.js / match.js | game_resumed | universal_bots_contract_test |

| R-BOT | البوتات الـ ٨٠ الموحّدة (bot_added) | game_bots.js / match.js | bot_added | universal_bots_contract_test |

| R-BOT | البوتات الـ ٨٠ الموحّدة (bot_removed) | game_bots.js / match.js | bot_removed | universal_bots_contract_test |

| R-BOT | البوتات الـ ٨٠ الموحّدة (bot_room_banned) | game_bots.js / match.js | bot_room_banned | universal_bots_contract_test |

| R-BOT | البوتات الـ ٨٠ الموحّدة (bot_room_unbanned) | game_bots.js / match.js | bot_room_unbanned | universal_bots_contract_test |

| R-BOT | البوتات الـ ٨٠ الموحّدة (player_removed) | game_bots.js / match.js | player_removed | universal_bots_contract_test |

| R-BOT | البوتات الـ ٨٠ الموحّدة (ownership_transferred) | game_bots.js / match.js | ownership_transferred | universal_bots_contract_test |
