# GamePlanet v9 (1.0.6+8) — changes from v8

1. Account deletion (`agora_token_worker/src/account_deletion.js`) now deletes `handles/{handle}` docs (query by uid). Fingerprint is read from the private doc first. Tests: `test/account_deletion_cleanup_test.mjs`.
2. `tool/backfill_users_v9.mjs`: one-time backfill, dry-run by default (`--apply`, `--phase handles|private|all`, `--keep-legacy`, `--project`, `--emulator host:port`). Idempotent; never overwrites an existing handle. Test: `tests/room_security/backfill_v9_test.mjs`.
3. Admin by email requires `email_verified == true` in `firestore.rules` `isAdmin()` and in Worker `verifyFirebaseUser`; `AppUser.isSystemAdmin(emailVerified:)` is display-only. Tests: rules, `ticket_reply_trigger_test.mjs`, `maintenance_broadcast_test.dart`.
4. Version 1.0.6+8 in pubspec, `app_status_client.dart`, `wrangler.toml` (LATEST), `app_status.js`. MIN_SUPPORTED stays 1.0.4. `tool/check_version_consistency.dart` did not exist in v8 (CI referenced it); it was added.
5. Tooltips for the 5 unlabeled buttons (3 close buttons in the Goalball settings dialog, 2 search-clear buttons in the admin center) in ar/en/fr/es. Test: `test/icon_button_labels_contract_test.dart`.
6. Privacy wording: removed the "90-day encrypted backups" claim and the immediate-deletion implication, in the in-app terms (4 languages) and in `hosting_pages/privacy.html` and `delete-account.html`. The hosted files were not in the v8 package, so they were rewritten (English and Arabic). Test: `test/hosting_pages_contract_test.dart`.
7. `email`, `deviceFingerprint`, `birthDate` moved out of `users/{uid}` into `users/{uid}/private/profile` (owner and admin read; owner write; admin list through collection group). Client, Worker moderation and the admin center updated. The backfill migrates old accounts. Test: `tests/room_security/v9_private_test.mjs`, `test/users_private_profile_contract_test.dart`.
8. Request volume: `/health` ping is 30 s while healthy (4 s only while recovering). Presence heartbeats were NOT slowed (see README). Test: `test/server_latency_monitor_test.dart`.
9. Support email: placeholder `SUPPORT_EMAIL_PLACEHOLDER` in `hosting_pages/privacy.html` and `hosting_pages/delete-account.html`.
10. `GAMEPLAN_UPDATE_URL` left empty. The forced-update screen now always shows the update button and falls back to the Google Play page of `com.oussama.gameplanet`. Test: `test/update_screen_fallback_test.dart`.
- Removed `android/gameplanet-package-debug-latest.txt` and `local.properties`.
