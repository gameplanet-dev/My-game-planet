# V13: Domino bots

Changed (Worker only, no Flutter/UI change):
- NEW agora_token_worker/src/imported_games/domino/bot_strategy.js: bot brain (pure functions).
- agora_token_worker/src/imported_games/domino/match.js: botAct uses it; public pass/draw history per round.
- NEW agora_token_worker/test/imported_games/domino/bot_strategy_test.mjs (10 tests).
- NEW agora_token_worker/tool/simulate_domino_bots.mjs (npm run simulate:domino-bots -- --matches 300).
- agora_token_worker/package.json: simulate:domino-bots script.

Bots never see opponent hands. normal/standard: tracks played and unseen tiles, remembers numbers opponents passed on, 1-ply scoring, sometimes second-best. hard/champion: samples consistent opponent hands, plays every legal move out to round end, exact search in the 2-player endgame.

Simulation (300 matches to 100 points, seed 7, 2 players): hard vs random 88.0%, hard vs normal 66.3%, normal vs random 78.0%.
