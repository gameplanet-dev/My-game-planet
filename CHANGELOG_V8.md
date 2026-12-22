# Changelog v8 (built on v7, 2026-11-24)

Fixes the 3 medium findings from the v7 ticket/support/admin-center security review. Low findings intentionally untouched. Nothing deployed.

## firestore.rules

- `supportTickets` create: closed field list (`hasOnly` over exactly the client-written fields), `status` forced to `underReview`, `adminReply` impossible at create, `email` must equal `request.auth.token.email.lower()`, `createdAt`/`updatedAt` pinned to `request.time`.
- `users` read split: `allow get: if signedIn()` (individual profiles the app needs) and `allow list: if isAdmin()` (admin center only). Previously any signed-in user could dump the entire collection.
- New `handles/{handleId}` collection: doc id is the normalized handle; `get` for any signed-in user, no `list`, create/update/delete bound to the owning `uid` with `updatedAt == request.time`. Backs handle-uniqueness without a `users` list query.

## agora_token_worker

- `src/index.js`: `notificationEventFromFirestore` took `isAdmin` as an explicit parameter (it previously referenced out-of-scope `firebaseUser`, throwing ReferenceError → 500 on every `ticketReply` trigger; the feature shipped dead).
- `test/integration/ticket_reply_trigger_test.mjs` (new): real-endpoint integration test via `wrangler dev` for `POST /v1/notifications/trigger` type `ticketReply` (admin 204 / non-admin 403 / missing ticket 403 / no reply 403 / no token 401). Mutation-checked: reintroducing the bug fails 4/5.
- `test/integration/fake_firebase.mjs`: serves `users/{uid}` and `supportTickets/{id}` documents; `registerToken` accepts an email override.

## Flutter client

- `user_profile_repository.dart`: `_ensureHandleAvailable` now claims the handle in `handles/{handle}` inside a transaction (no more `users` list query; race window closed) and returns the previous handle; `save` releases it after a successful write.
- `test/blocked_paths_contract_test.dart`: handle-uniqueness contract updated to the new design (transactional claim, release-after-save, no `users` handle query).

## Test tooling

- `tests/room_security/v8_support_users_test.mjs` (new, emulator): 29 checks covering the three fixes; `npm test` now runs it after `rules_test.mjs` (75/75).
- `tool/verify_firestore_rules.py`: ticket cases bound to the auth-token email; new negative cases (extra field, fake admin reply, spoofed email, born-resolved); new `users` read-split and `handles` sections. Not run here (needs live GCP token).

## Known follow-ups

- Old builds (v7 and earlier) fail profile saves once these rules deploy: ship v8 through the existing forced-update gate together with the rules.
- Pre-v8 handles have no `handles/` claim docs; a one-time Admin SDK backfill is needed to reserve them.
