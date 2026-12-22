# خريطة تتبع قواعد حزمة الاختبار — RULES.ar.md

| المعرّف | القاعدة | تنفيذ Worker | رسالة البروتوكول | الاختبار |
|---|---|---|---|---|
| R-001 | العضو يستطيع الانضمام | route.js / match.js | join | member_can_join |
| R-002 | غير العضو يُرفض | route.js | error | non_member_is_rejected |
| R-003 | حركة خارج الدور تُرفض | match.js | error | out_of_turn_move_is_rejected |
| R-004 | حركة قانونية تغيّر الحالة | match.js | event | legal_move_changes_state |
| R-005 | الجولة يمكن أن تنتهي | match.js | snapshot | round_can_finish |
| R-006 | المالك يستطيع استبدال لاعب | match.js | replace_player | owner_can_replace_player |
| R-007 | الاستبدال يرث الحالة السلطوية | match.js | player_replaced | replacement_inherits_authoritative_state |
| R-008 | الاستبدال يرفض المتفرج أو العضو النشط | match.js | error | replacement_rejects_spectator_or_active_member |
| R-009 | الاستبدال يرفض الانتقال غير الآمن | match.js | error | replacement_rejects_unsafe_transition |
