# قائمة تحقق ما قبل نشر لعبة domino

- [ ] راجعت تقرير بوابة الجودة وgame-protocol.json.
- [ ] نجح flutter analyze.
- [ ] نجح flutter test.
- [ ] نجح npm run test:goalball-bots.
- [ ] نجح npm run test:ninety-nine.
- [ ] نجح npm run test:imported-games.
- [ ] اختبرت حسابين مختلفين على هاتفين.
- [ ] اختبرت TalkBack وكل العناصر التفاعلية مسماة.
- [ ] اختبرت حركة قانونية وحركة مرفوضة والدور ونهاية الجولة.
- [ ] اختبرت فقد الاتصال والعودة.
- [ ] نفذت النشر يدوياً من مجلد العامل بعد كل ما سبق: `cd agora_token_worker && npm run deploy` (أو `npx wrangler deploy --config wrangler.toml`).

فحوص بشرية مطلوبة لهذه اللعبة:
- [ ] two_accounts
- [ ] talkback
- [ ] legal_and_illegal_moves
- [ ] connection_loss_and_restore

