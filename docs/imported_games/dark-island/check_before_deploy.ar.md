# قائمة تحقق ما قبل نشر لعبة dark-island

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
- [ ] نفذت النشر من داخل agora_token_worker بـ`npm run deploy` (أي `npx wrangler deploy --config wrangler.toml`) بعد كل ما سبق، وتأكدت من Version ID الجديد.

فحوص بشرية مطلوبة لهذه اللعبة:
- [ ] two_accounts
- [ ] talkback
- [ ] legal_and_illegal_moves
- [ ] connection_loss_and_restore

