import test from 'node:test';
import assert from 'node:assert/strict';

let matchModule;
try {
  matchModule = await import('../../../src/imported_games/clash-of-geniuses/match.js');
} catch (_) {
  matchModule = await import('../worker/match.js');
}
const {
  ClashOfGeniusesMatchObject,
  QUESTION_BANK,
  shuffleIndices,
  startingLivesForQuestionCount,
  COMEBACK_STREAK_TARGET,
  createCogTeams,
  activePairForCogRound,
} = matchModule;

let routeModule;
try {
  routeModule = await import('../../../src/imported_games/clash-of-geniuses/route.js');
} catch (_) {
  routeModule = await import('../worker/route.js');
}
const { handleGameRoute } = routeModule;

function createMockSocket(uid, isOwner = false, roomMembers = []) {
  const sent = [];
  const attachment = { uid, isOwner, roomId: 'room_cog_123', roomMembers, languageCode: 'ar' };
  return {
    sent,
    deserializeAttachment: () => attachment,
    serializeAttachment: (data) => Object.assign(attachment, data),
    send: (msg) => sent.push(JSON.parse(msg)),
    close: () => {}
  };
}

async function setupGame(players = []) {
  const mockStorage = new Map();
  const alarms = [];
  const ctx = {
    storage: {
      get: async (key) => mockStorage.get(key) || null,
      put: async (key, val) => mockStorage.set(key, val),
      setAlarm: async (at) => { alarms.push(at); },
      deleteAlarm: async () => { alarms.push(null); }
    }
  };
  const game = new ClashOfGeniusesMatchObject(ctx, {});
  game.isTest = true;
  game.alarms = alarms;
  await game.ensureState('room_cog_123');
  game.state.players = players.map((p) => ({ ...p }));
  for (const p of game.state.players) {
    game.state.scores[p.id] = p.score || 0;
  }
  return game;
}

// ─────────────────────────────────────────────────────────────────────────────
// سيناريوهات البروتوكول المطلوبة
// ─────────────────────────────────────────────────────────────────────────────

test('member_can_join', async () => {
  const game = await setupGame([]);
  const socket = createMockSocket('user_1', true, [{ userId: 'user_1', displayName: 'مالك الغرفة' }]);
  game.getSockets = () => [socket];
  game.handleMemberConnect('user_1', true, [{ userId: 'user_1', displayName: 'مالك الغرفة' }]);
  await game.webSocketMessage(socket, JSON.stringify({ type: 'join' }));

  assert.equal(game.state.players.length, 1);
  assert.equal(game.state.players[0].id, 'user_1');
  const snapshot = socket.sent.find((m) => m.type === 'snapshot');
  assert.ok(snapshot, 'يجب إرسال snapshot عند انضمام العضو');
  assert.equal(snapshot.state.roomId, 'room_cog_123');
});

// كان هذا الاختبار سابقًا لا يختبر اللعبة إطلاقًا: كان يبني دالة محلية تُعيد
// كائنًا مكتوبًا يدويًا ثم يؤكد على قيمه (`assert.equal(result.status, 403)`
// حيث 403 مكتوبة في السطر نفسه). أي أنه كان يؤكد أن 403 تساوي 403.
// والآن يمرّ على مسار الخادم الحقيقي `handleGameRoute`.
function createShared({
  user = { uid: 'user_1' },
  membership = { configured: true, isMember: true },
  owner = false,
  members = [{ userId: 'user_1', role: 'owner' }],
} = {}) {
  return {
    response: (data, status = 200) =>
      new Response(JSON.stringify(data), {
        status,
        headers: { 'content-type': 'application/json' },
      }),
    verifyFirebaseUser: async () => user,
    verifyRoomMembership: async () => membership,
    verifyRoomOwner: async () => owner,
    verifyRoomGameManager: async () => false,
    readRoomMemberEligibility: async () => ({ ok: true, members }),
  };
}

function createEnv(captured) {
  return {
    CLASH_OF_GENIUSES_MATCH: {
      idFromName: (name) => name,
      get: () => ({
        fetch: async (request) => {
          captured.push(request);
          return new Response('upgraded', { status: 200 });
        },
      }),
    },
  };
}

function routeRequest({ uid = 'user_1', query = '' } = {}) {
  return new Request(
    `https://gameplanet.test/v1/clash-of-geniuses/room_cog_123${query}`,
    {
      method: 'GET',
      headers: {
        Upgrade: 'websocket',
        Authorization: 'Bearer fake-token',
        'X-GamePlanet-User-Id': uid,
      },
    },
  );
}

test('non_member_is_rejected', async () => {
  const captured = [];
  const response = await handleGameRoute(
    routeRequest(),
    createEnv(captured),
    new URL('https://gameplanet.test/v1/clash-of-geniuses/room_cog_123'),
    createShared({ membership: { configured: true, isMember: false } }),
  );

  assert.equal(response.status, 403);
  const body = await response.json();
  assert.equal(body.error, 'room_membership_required');
  assert.equal(captured.length, 0, 'غير العضو لا يجب أن يصل إلى كائن المباراة');
});

test('unauthenticated_is_rejected', async () => {
  const captured = [];
  const response = await handleGameRoute(
    routeRequest(),
    createEnv(captured),
    new URL('https://gameplanet.test/v1/clash-of-geniuses/room_cog_123'),
    createShared({ user: null }),
  );

  assert.equal(response.status, 401);
  assert.equal(captured.length, 0);
});

test('client_supplied_owner_id_is_ignored', async () => {
  // **حارس أمني.** كان مسار اللعبة يقرأ `?ownerId=` من العميل ويثق به:
  // أي عضو يمرّر معرّفه هو يصبح «مالكًا» بكل الصلاحيات. هذا الاختبار يفشل
  // إذا عادت تلك الثقة يومًا.
  const captured = [];
  const response = await handleGameRoute(
    routeRequest({ uid: 'attacker', query: '?ownerId=attacker' }),
    createEnv(captured),
    new URL('https://gameplanet.test/v1/clash-of-geniuses/room_cog_123?ownerId=attacker'),
    createShared({
      user: { uid: 'attacker' },
      membership: { configured: true, isMember: true },
      owner: false,
      members: [
        { userId: 'real_owner', role: 'owner' },
        { userId: 'attacker', role: 'member' },
      ],
    }),
  );

  assert.equal(response.status, 200);
  assert.equal(captured.length, 1, 'العضو يجب أن يصل إلى كائن المباراة');
  const forwarded = captured[0];
  assert.equal(
    forwarded.headers.get('X-GamePlanet-Is-Owner'),
    'false',
    'معرّف المالك القادم من العميل يجب ألا يمنح الملكية',
  );
  assert.equal(
    forwarded.headers.get('X-GamePlanet-Can-Manage-Game'),
    'false',
  );
  assert.equal(
    forwarded.headers.get('X-GamePlanet-Room-Owner-Id'),
    'real_owner',
    'معرّف المالك يجب أن يُشتقّ من الخادم',
  );
});

test('empty_member_list_does_not_grant_ownership', async () => {
  const captured = [];
  await handleGameRoute(
    routeRequest({ uid: 'stranger' }),
    createEnv(captured),
    new URL('https://gameplanet.test/v1/clash-of-geniuses/room_cog_123'),
    createShared({
      user: { uid: 'stranger' },
      membership: { configured: true, isMember: true },
      owner: false,
      members: [],
    }),
  );

  assert.equal(captured.length, 1);
  assert.equal(
    captured[0].headers.get('X-GamePlanet-Is-Owner'),
    'false',
    'فشل قراءة الأعضاء يجب ألا يُرقّي أحدًا إلى مالك',
  );
});

test('owner_can_start_match', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_2', name: 'لاعب 2', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', true);
  const s2 = createMockSocket('user_2', false);
  game.getSockets = () => [s1, s2];

  await game.webSocketMessage(s1, JSON.stringify({
    type: 'start_game',
    payload: { questionCount: 5, roundDurationSeconds: 15, category: 'finance' }
  }));

  assert.equal(game.state.status, 'in_progress');
  assert.equal(game.state.totalRounds, 5);
  assert.equal(game.state.currentRound, 1);
  assert.equal(game.state.roundState, 'answering');
  game.clearAllTimers();

  const started = s1.sent.find((m) => m.type === 'game_started');
  assert.ok(started);
  assert.equal(started.totalRounds, 5);
});

test('non_owner_cannot_start_match', async () => {
  // **هذا الاختبار يحلّ محلّ `first_human_can_start_when_is_owner_header_is_false`.**
  // كان السابق يؤكد أن أول لاعب بشري يستطيع بدء المباراة حتى لو كانت ترويسة
  // المالك `false` — أي أنه كان يرسّخ استحواذ أول داخل على سلطة الغرفة.
  const game = await setupGame([
    { id: 'user_1', name: 'لاعب 1', score: 0, isBot: false },
    { id: 'user_2', name: 'لاعب 2', score: 0, isBot: false }
  ]);
  game.state.ownerId = 'user_2';
  const s1 = createMockSocket('user_1', false);
  game.getSockets = () => [s1];

  await game.webSocketMessage(s1, JSON.stringify({
    type: 'start_game',
    payload: { questionCount: 5, roundDurationSeconds: 15, category: 'finance' }
  }));

  assert.equal(game.state.status, 'waiting', 'المباراة يجب ألا تبدأ');
  const error = s1.sent.find((m) => m.type === 'error');
  assert.ok(error);
  assert.equal(error.message, 'owner_only_can_start');
  game.clearAllTimers();
});

test('legal_answer_submitted', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_2', name: 'لاعب 2', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];

  await game.handleStartGame(s1, 'user_1', true, { questionCount: 5 });
  game.clearAllTimers();

  const question = game.state.currentQuestion;
  assert.ok(question);

  await game.webSocketMessage(s1, JSON.stringify({
    type: 'submit_answer',
    payload: { questionId: question.id, answerIndex: 1 }
  }));

  assert.equal(game.state.answers['user_1'], 1);
  const submitted = s1.sent.find((m) => m.type === 'answer_submitted');
  assert.ok(submitted);
  assert.equal(submitted.playerId, 'user_1');
  game.clearAllTimers();
});

test('illegal_answer_rejected', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_2', name: 'متسابق 2', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];

  await game.handleStartGame(s1, 'user_1', true, { questionCount: 5 });
  game.clearAllTimers();

  // Wrong question ID
  await game.webSocketMessage(s1, JSON.stringify({
    type: 'submit_answer',
    payload: { questionId: 'fake_id', answerIndex: 1 }
  }));

  const errorMsg = s1.sent.find((m) => m.type === 'error');
  assert.ok(errorMsg);
  assert.equal(errorMsg.message, 'invalid_question_id');
  game.clearAllTimers();
});

// ─────────────────────────────────────────────────────────────────────────────
// نظام النقاط الحقيقي: نقاط بقاء تُخصم عند الخطأ (RULES.ar.md §5)
// ─────────────────────────────────────────────────────────────────────────────

test('correct_answer_keeps_survival_score', async () => {
  // **اسم هذا الاختبار كان `correct_answer_scores_point`، وكان مضلِّلًا.**
  // كان يؤكد أن الرصيد 5 بعد إجابة صحيحة، و5 هي الرصيد الابتدائي (عدد الأسئلة)
  // لا نقطة مكتسبة. أي أنه كان يحرس النظام المقلوب باعتباره صحيحًا. والآن
  // يسمّي السلوك الحقيقي: الإجابة الصحيحة **لا تُنقص** ولا تُقصي.
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_2', name: 'متسابق 2', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];

  await game.handleStartGame(s1, 'user_1', true, { questionCount: 5 });
  game.clearAllTimers();

  assert.equal(
    game.state.scores['user_1'],
    4,
    'الرصيد الابتدائي متناسب مع عدد الأسئلة (10 أو أقل ← 4 أرواح)',
  );

  const question = game.state.currentQuestion;
  await game.webSocketMessage(s1, JSON.stringify({
    type: 'submit_answer',
    payload: { questionId: question.id, answerIndex: question.answer }
  }));

  game.clearAllTimers();
  assert.equal(game.state.scores['user_1'], 4, 'الإجابة الصحيحة لا تُنقص الرصيد');
  assert.equal(game.state.players[0].eliminated, false);
  assert.equal(game.state.roundState, 'revealed');
});

test('wrong_answer_costs_one_survival_point', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_2', name: 'متسابق 2', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];

  await game.handleStartGame(s1, 'user_1', true, { questionCount: 5 });
  game.clearAllTimers();

  const question = game.state.currentQuestion;
  const wrongIndex = [0, 1, 2].find((idx) => idx !== question.answer);
  await game.webSocketMessage(s1, JSON.stringify({
    type: 'submit_answer',
    payload: { questionId: question.id, answerIndex: wrongIndex }
  }));

  game.clearAllTimers();
  assert.equal(game.state.scores['user_1'], 3, 'الإجابة الخاطئة تخصم نقطة واحدة');
  assert.equal(game.state.players[0].eliminated, false);
});

test('reaching_zero_eliminates_player_and_broadcasts_event', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_2', name: 'لاعب 2', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', true);
  const s2 = createMockSocket('user_2', false);
  game.getSockets = () => [s1, s2];

  await game.handleStartGame(s1, 'user_1', true, { questionCount: 5 });
  game.clearAllTimers();

  // نُهبط رصيد اللاعب الأول إلى نقطة واحدة ثم نُخطئ، فيصل إلى الصفر.
  game.state.players[0].score = 1;
  game.state.scores['user_1'] = 1;

  const question = game.state.currentQuestion;
  const wrongIndex = [0, 1, 2].find((idx) => idx !== question.answer);
  await game.webSocketMessage(s1, JSON.stringify({
    type: 'submit_answer',
    payload: { questionId: question.id, answerIndex: wrongIndex }
  }));

  // الجولة لا تُقيَّم إلا بعد إجابة كل الحاضرين أو انتهاء المهلة، واللاعب
  // الثاني متصل فيجب أن يجيب حتى يُحسم الدور فورًا.
  await game.webSocketMessage(s2, JSON.stringify({
    type: 'submit_answer',
    payload: { questionId: question.id, answerIndex: question.answer }
  }));

  game.clearAllTimers();
  assert.equal(game.state.players[0].eliminated, true, 'الصفر يُقصي اللاعب');
  const eliminated = s1.sent.find((m) => m.type === 'player_eliminated');
  assert.ok(eliminated, 'يجب بثّ player_eliminated');
  assert.equal(eliminated.playerId, 'user_1');
});

test('round_timeout_evaluates_answers', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_2', name: 'متسابق 2', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];

  await game.handleStartGame(s1, 'user_1', true, { questionCount: 5 });
  game.clearAllTimers();

  game.triggerRoundTimeout();
  game.clearAllTimers();

  assert.equal(game.state.roundState, 'revealed');
  const resultMsg = s1.sent.find((m) => m.type === 'round_result');
  assert.ok(resultMsg);
  assert.equal(resultMsg.roundNumber, 1);
});

test('round_is_not_evaluated_twice', async () => {
  // حارس ضد التقييم المزدوج: تقييم الجولة مرتين يخصم نقطتين على خطأ واحد.
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_2', name: 'متسابق 2', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];

  await game.handleStartGame(s1, 'user_1', true, { questionCount: 5 });
  game.clearAllTimers();

  game.triggerRoundTimeout();
  const scoreAfterFirst = game.state.scores['user_1'];
  game.triggerRoundTimeout();
  game.triggerRoundTimeout();
  game.clearAllTimers();

  assert.equal(game.state.scores['user_1'], scoreAfterFirst, 'التقييم الثاني يجب ألا يخصم');
  const results = s1.sent.filter((m) => m.type === 'round_result');
  assert.equal(results.length, 1, 'round_result يجب أن يُبَثّ مرة واحدة');
});

test('owner_can_pause_and_resume', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_2', name: 'متسابق 2', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];

  await game.handleStartGame(s1, 'user_1', true, { questionCount: 5 });
  game.clearAllTimers();

  await game.webSocketMessage(s1, JSON.stringify({ type: 'pause_game' }));
  assert.equal(game.state.status, 'paused');
  assert.ok(s1.sent.find((m) => m.type === 'game_paused'));

  await game.webSocketMessage(s1, JSON.stringify({ type: 'resume_game' }));
  assert.equal(game.state.status, 'in_progress');
  assert.ok(s1.sent.find((m) => m.type === 'game_resumed'));

  await game.webSocketMessage(s1, JSON.stringify({ type: 'stop_game' }));
  assert.equal(game.state.status, 'waiting');
  assert.ok(s1.sent.find((m) => m.type === 'game_stopped'));
});

test('answers_are_rejected_while_paused', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_2', name: 'متسابق 2', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];

  await game.handleStartGame(s1, 'user_1', true, { questionCount: 5 });
  game.clearAllTimers();
  const question = game.state.currentQuestion;

  await game.webSocketMessage(s1, JSON.stringify({ type: 'pause_game' }));
  s1.sent.length = 0;

  await game.webSocketMessage(s1, JSON.stringify({
    type: 'submit_answer',
    payload: { questionId: question.id, answerIndex: 0 }
  }));

  assert.equal(game.state.answers['user_1'], undefined, 'لا تُقبل إجابة أثناء الإيقاف');
  const error = s1.sent.find((m) => m.type === 'error');
  assert.ok(error);
  assert.equal(error.message, 'game_paused');
  game.clearAllTimers();
});

test('resume_rearms_round_alarm_with_remaining_time', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_2', name: 'متسابق 2', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];

  await game.handleStartGame(s1, 'user_1', true, { questionCount: 5, roundDurationSeconds: 20 });
  game.clearAllTimers();
  game.state.remainingSeconds = 8;
  game.state.phaseDeadline = Date.now() + 8000;
  game.alarms.length = 0;

  await game.webSocketMessage(s1, JSON.stringify({ type: 'pause_game' }));
  assert.equal(game.alarms[game.alarms.length - 1], null, 'الإيقاف يمسح المنبّه');

  await game.webSocketMessage(s1, JSON.stringify({ type: 'resume_game' }));
  const rearmed = game.alarms.filter((a) => a !== null);
  assert.ok(rearmed.length > 0, 'الاستئناف يجب أن يُعيد تسليح المنبّه');
  const delay = rearmed[rearmed.length - 1] - Date.now();
  assert.ok(
    delay > 5000 && delay <= 8000,
    `المنبّه يجب أن يُضبط على الزمن المتبقّي (~8s) لا على مدة الجولة، والقيمة المقيسة ${delay}ms`,
  );
  game.clearAllTimers();
});

test('pause_flag_is_cleared_when_match_starts_or_stops', async () => {
  // الخلل الأصلي: (بدء ← إيقاف مؤقت ← إيقاف ← بدء) كان يترك `paused = true`
  // مع `status = in_progress`، فيمسح `alarm()` منبّهه فورًا في كل جولة.
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_2', name: 'متسابق 2', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];

  await game.handleStartGame(s1, 'user_1', true, { questionCount: 5 });
  game.clearAllTimers();
  await game.webSocketMessage(s1, JSON.stringify({ type: 'pause_game' }));
  assert.equal(game.state.paused, true);

  await game.webSocketMessage(s1, JSON.stringify({ type: 'stop_game' }));
  assert.equal(game.state.paused, false, 'الإيقاف الكامل يجب أن يُصفّر علم التجميد');

  await game.webSocketMessage(s1, JSON.stringify({ type: 'pause_game' }));
  await game.webSocketMessage(s1, JSON.stringify({ type: 'stop_game' }));
  await game.handleStartGame(s1, 'user_1', true, { questionCount: 5 });
  assert.equal(game.state.paused, false, 'البدء الجديد يجب أن يُصفّر علم التجميد');
  assert.equal(game.state.pausedAt, null);
  game.clearAllTimers();
});

test('match_finishes_with_winner', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'أحمد', score: 4 },
    { id: 'user_2', name: 'سارة', score: 2 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];

  game.checkMatchFinished();
  assert.equal(game.state.status, 'finished');
  assert.equal(game.state.winnerId, 'user_1');

  const matchWon = s1.sent.find((m) => m.type === 'match_won');
  assert.ok(matchWon);
  assert.equal(matchWon.winnerId, 'user_1');
  assert.equal(matchWon.maxScore, 4);
});

test('tie_has_no_winner', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'أحمد', score: 3 },
    { id: 'user_2', name: 'سارة', score: 3 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];

  game.checkMatchFinished();
  assert.equal(game.state.winnerId, null, 'التعادل لا فائز فيه');

  const matchWon = s1.sent.find((m) => m.type === 'match_won');
  assert.equal(matchWon.winnerId, null);
});

test('owner_can_replace_player', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_old', name: 'لاعب غائب', score: 3 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1, createMockSocket('user_new', false, [{ userId: 'user_new', isListener: false }])];

  await game.webSocketMessage(s1, JSON.stringify({
    type: 'replace_player',
    payload: {
      outgoingPlayerId: 'user_old',
      incomingPlayerId: 'user_new',
      incomingPlayerName: 'لاعب بديل'
    }
  }));

  const replaced = s1.sent.find((m) => m.type === 'player_replaced');
  assert.ok(replaced);
  assert.equal(replaced.incomingPlayerId, 'user_new');
});

test('replacement_inherits_authoritative_state', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_old', name: 'لاعب قديم', score: 5 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1, createMockSocket('user_sub', false, [{ userId: 'user_sub', isListener: false }])];

  await game.handleReplacePlayer(s1, true, {
    outgoingPlayerId: 'user_old',
    incomingPlayerId: 'user_sub',
    incomingPlayerName: 'البديل'
  });

  assert.equal(game.state.scores['user_sub'], 5);
  const newPlayer = game.state.players.find((p) => p.id === 'user_sub');
  assert.ok(newPlayer);
  assert.equal(newPlayer.score, 5);
});

test('replacement_inherits_eliminated_flag', async () => {
  // البديل كان يُبنى بلا `eliminated`، فيعود حيًّا برصيد صفر ويُقصى عند أول
  // إجابة خاطئة — أي أن استبدال لاعب مُقصى كان بلا فائدة.
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_out', name: 'مُقصى', score: 0, eliminated: true }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1, createMockSocket('user_in', false, [{ userId: 'user_in', isListener: false }])];

  await game.handleReplacePlayer(s1, true, {
    outgoingPlayerId: 'user_out',
    incomingPlayerId: 'user_in',
    incomingPlayerName: 'البديل'
  });

  const replacement = game.state.players.find((p) => p.id === 'user_in');
  assert.ok(replacement);
  assert.equal(replacement.eliminated, true, 'البديل يجب أن يرث الإقصاء');
});

test('replacement_rejects_spectator_or_active_member', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_2', name: 'لاعب نشط', score: 2 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];

  await game.handleReplacePlayer(s1, true, {
    outgoingPlayerId: 'user_2',
    incomingPlayerId: 'user_1', // Already in match!
    incomingPlayerName: 'المالك نفسه'
  });

  const errorMsg = s1.sent.find((m) => m.message === 'replacement_rejects_spectator_or_active_member');
  assert.ok(errorMsg);
});

test('replacement_rejects_unsafe_transition', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];
  game.state.status = 'finished';

  await game.handleReplacePlayer(s1, true, {
    outgoingPlayerId: 'user_1',
    incomingPlayerId: 'user_new',
    incomingPlayerName: 'جديد'
  });

  const errorMsg = s1.sent.find((m) => m.message === 'replacement_rejects_unsafe_transition');
  assert.ok(errorMsg);
});

test('replacement_rejected_while_round_result_is_revealed', async () => {
  // R-REPLACE-15 ينصّ على رفض الاستبدال «أثناء مرحلة كشف النتيجة» أيضًا،
  // وكان الفحص يقتصر على حالة النهاية `finished`.
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_2', name: 'لاعب', score: 2 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];
  game.state.status = 'in_progress';
  game.state.roundState = 'revealed';

  await game.handleReplacePlayer(s1, true, {
    outgoingPlayerId: 'user_2',
    incomingPlayerId: 'user_new',
    incomingPlayerName: 'جديد'
  });

  const errorMsg = s1.sent.find((m) => m.message === 'replacement_rejects_unsafe_transition');
  assert.ok(errorMsg, 'الاستبدال يجب أن يُرفض أثناء كشف النتيجة');
});

test('bot_can_be_added_and_makes_move', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];

  await game.webSocketMessage(s1, JSON.stringify({
    type: 'add_bot',
    payload: { difficulty: 'hard', languageCode: 'ar' }
  }));

  assert.equal(game.state.bots.length, 1);
  assert.equal(game.state.players.length, 2);
  const botAdded = s1.sent.find((m) => m.type === 'bot_added');
  assert.ok(botAdded);
  assert.equal(botAdded.difficulty, 'hard');

  const bot = game.state.bots[0];
  game.state.roundState = 'answering';
  game.state.status = 'in_progress';
  const success = game.submitAnswerInternal(bot.id, 0);
  assert.ok(success);
  assert.equal(game.state.answers[bot.id], 0);

  game.state.status = 'waiting';
  await game.webSocketMessage(s1, JSON.stringify({
    type: 'remove_bot',
    payload: { botId: bot.id }
  }));
  assert.equal(game.state.bots.length, 0);
  assert.equal(game.state.players.length, 1);
});

test('bots_are_locked_while_match_is_running', async () => {
  // RULES.ar.md §6: البوتات تُضاف قبل بدء المباراة. وبوت يدخل مباراة جارية
  // يبدأ برصيد صفر بينما غيره على رصيد عدد الأسئلة فيُقصى عند أول خطأ.
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_2', name: 'متسابق 2', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];

  await game.handleStartGame(s1, 'user_1', true, { questionCount: 5 });
  game.clearAllTimers();
  const before = game.state.players.length;

  await game.webSocketMessage(s1, JSON.stringify({
    type: 'add_bot',
    payload: { difficulty: 'normal', languageCode: 'ar' }
  }));

  assert.equal(game.state.players.length, before, 'لا يُضاف بوت أثناء المباراة');
  const error = s1.sent.find((m) => m.type === 'error');
  assert.equal(error.message, 'bots_locked_during_match');
  game.clearAllTimers();
});

test('disconnected_player_does_not_stall_the_round', async () => {
  // لاعب يغادر كان يبقى في `players` فلا تكتمل «أجاب الجميع» أبدًا، فتنتهي
  // كل جولة بمهلتها الكاملة. والآن الانتظار محصور بمن له اتصال حيّ.
  const game = await setupGame([
    { id: 'user_1', name: 'لاعب 1', score: 0 },
    { id: 'user_2', name: 'لاعب 2', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', false);
  const s2 = createMockSocket('user_2', true);
  game.getSockets = () => [s1, s2];

  await game.handleStartGame(s2, 'user_2', true, { questionCount: 5 });
  game.clearAllTimers();
  const question = game.state.currentQuestion;

  await game.webSocketMessage(s1, JSON.stringify({
    type: 'submit_answer',
    payload: { questionId: question.id, answerIndex: 0 }
  }));
  assert.equal(game.state.roundState, 'answering', 'لم يُجب الجميع بعد');

  // لاعب 2 يقطع الاتصال: صار الانتظار على لاعب 1 وحده وقد أجاب.
  game.getSockets = () => [s1];
  await game.webSocketClose(s2);

  assert.equal(game.state.roundState, 'revealed', 'الجولة يجب أن تُحسم بعد الانقطاع');
  game.clearAllTimers();
});

test('owner_can_start_languages_category_with_target_language', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_2', name: 'لاعب 2', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];

  await game.webSocketMessage(s1, JSON.stringify({
    type: 'start_game',
    payload: { questionCount: 10, roundDurationSeconds: 20, category: 'languages', targetLanguage: 'fr' }
  }));

  assert.equal(game.state.status, 'in_progress');
  assert.equal(game.state.category, 'languages');
  assert.equal(game.state.targetLanguage, 'fr');
  assert.equal(game.state.totalRounds, 10);
  assert.equal(game.state.roundDurationSeconds, 20);

  const newRound = s1.sent.find((m) => m.type === 'new_round');
  assert.ok(newRound);
  assert.ok(newRound.question.prompt, 'Question prompt must exist in French');
  game.clearAllTimers();
});

test('owner_can_restart_match_while_in_progress_and_switch_category', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'المالك', score: 0 },
    { id: 'user_2', name: 'لاعب 2', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];

  // 1. Start languages category in Spanish
  await game.webSocketMessage(s1, JSON.stringify({
    type: 'start_game',
    payload: { questionCount: 10, roundDurationSeconds: 15, category: 'languages', targetLanguage: 'es' }
  }));
  assert.equal(game.state.status, 'in_progress');
  assert.equal(game.state.category, 'languages');
  assert.equal(game.state.targetLanguage, 'es');

  // 2. Restart match with finance category while in_progress - must succeed without error
  await game.webSocketMessage(s1, JSON.stringify({
    type: 'start_game',
    payload: { questionCount: 15, roundDurationSeconds: 20, category: 'finance', targetLanguage: 'ar' }
  }));
  assert.equal(game.state.status, 'in_progress');
  assert.equal(game.state.category, 'finance');
  assert.equal(game.state.totalRounds, 15);
  assert.equal(game.state.currentRound, 1);
  game.clearAllTimers();
});

// ─────────────────────────────────────────────────────────────────────────────
// خلط الخيارات وبنك الأسئلة
// ─────────────────────────────────────────────────────────────────────────────

test('option_shuffle_is_a_fair_permutation', async () => {
  // `sort(() => Math.random() - 0.5)` كان متحيّزًا، وكان الخيار الأول يبقى
  // في مكانه أكثر من غيره فيكسب ميزة غير عادلة.
  const seen = new Set();
  for (let i = 0; i < 6000; i += 1) {
    const indices = shuffleIndices(3);
    assert.deepEqual(
      [...indices].sort((a, b) => a - b),
      [0, 1, 2],
      'الناتج يجب أن يكون تبديلًا صحيحًا للخيارات الثلاثة',
    );
    seen.add(indices.join(''));
  }
  assert.equal(seen.size, 6, 'كل التباديل الستة يجب أن تظهر');

  // توزيع متقارب: كل تبديل قريب من السُّدس بفارق معقول.
  const counts = new Map();
  const rounds = 12000;
  for (let i = 0; i < rounds; i += 1) {
    const key = shuffleIndices(3).join('');
    counts.set(key, (counts.get(key) || 0) + 1);
  }
  for (const [key, count] of counts) {
    const share = count / rounds;
    assert.ok(
      share > 0.12 && share < 0.22,
      `التبديل ${key} حصّته ${share.toFixed(3)} وهي بعيدة عن السُّدس المتوقّع`,
    );
  }
});

test('question_bank_is_usable', async () => {
  assert.ok(Array.isArray(QUESTION_BANK));
  assert.ok(QUESTION_BANK.length > 0);
  const sample = QUESTION_BANK[0];
  assert.ok(sample.id);
  assert.ok(sample.t && sample.t.ar && sample.t.ar[1].length === 3);
});

// ─────────────────────────────────────────────────────────────────────────────
// إزالة عضو من المباراة (remove_player)
//
// **ولماذا هذه المجموعة موجودة؟** لأن «حجر ورقة مقص» و«جزيرة الظلام» تسجّلان
// خطّاف الغرفة `handleMemberRemoved` وهذا لم يكن يُسجّله. وبلا هذا المسار يبقى
// المطرود في `state.players` حتى يُغلق عميله مقبسه — وبما أنه لن يجيب فلا
// تتحقّق «أجاب جميع الأحياء» أبدًا، فتنتهي كل جولة بمهلتها الكاملة (١٥ أو ٢٠
// ثانية) بدل أن تُحسم بإجابة الحاضرين.
// ─────────────────────────────────────────────────────────────────────────────

test('owner_can_remove_member_and_round_resolves_without_them', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'لاعب 1', score: 0 },
    { id: 'user_2', name: 'المالك', score: 0 },
    { id: 'user_3', name: 'لاعب 3', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', false);
  const s2 = createMockSocket('user_2', true);
  const s3 = createMockSocket('user_3', false);
  game.getSockets = () => [s1, s2, s3];

  await game.handleStartGame(s2, 'user_2', true, { questionCount: 5 });
  game.clearAllTimers();
  const question = game.state.currentQuestion;

  const answer = (socket) => game.webSocketMessage(socket, JSON.stringify({
    type: 'submit_answer',
    payload: { questionId: question.id, answerIndex: 0 }
  }));

  await answer(s1);
  await answer(s2);
  // اللاعب الثالث لم يجب ولن يجيب: هو مطرود ومقبسه ما زال مفتوحًا.
  assert.equal(game.state.roundState, 'answering', 'لم يُجب الجميع بعد');

  await game.webSocketMessage(s2, JSON.stringify({
    type: 'remove_player',
    payload: { playerId: 'user_3' }
  }));

  assert.equal(game.state.players.length, 2, 'المطرود يُنزع من قائمة اللاعبين');
  assert.ok(!game.state.players.some((p) => p.id === 'user_3'));
  assert.equal(game.state.roundState, 'revealed', 'الجولة تُحسم بإجابة الحاضرين فورًا');
  game.clearAllTimers();
});

test('removing_a_member_broadcasts_player_removed', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'لاعب 1', score: 0 },
    { id: 'user_2', name: 'المالك', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', false);
  const s2 = createMockSocket('user_2', true);
  game.getSockets = () => [s1, s2];

  await game.webSocketMessage(s2, JSON.stringify({
    type: 'remove_player',
    payload: { playerId: 'user_1' }
  }));

  const event = s1.sent.find((m) => m.type === 'player_removed');
  assert.ok(event, 'يجب بثّ player_removed');
  assert.equal(event.playerId, 'user_1');
  assert.equal(event.playerName, 'لاعب 1');
  assert.ok(s1.sent.some((m) => m.type === 'snapshot'), 'وتُتبع بلقطة محدَّثة');
  assert.ok(!(game.state.scores.user_1 >= 0), 'رصيد المُزال يُحذف');
});

test('non_owner_cannot_remove_another_member', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'لاعب 1', score: 0 },
    { id: 'user_2', name: 'لاعب 2', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', false);
  game.getSockets = () => [s1];

  await game.webSocketMessage(s1, JSON.stringify({
    type: 'remove_player',
    payload: { playerId: 'user_2' }
  }));

  assert.equal(game.state.players.length, 2, 'لا يُزيل لاعبٌ لاعبًا آخر');
  const error = s1.sent.find((m) => m.type === 'error');
  assert.equal(error.message, 'owner_only');
});

test('member_can_remove_itself', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'لاعب 1', score: 0 },
    { id: 'user_2', name: 'لاعب 2', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', false);
  game.getSockets = () => [s1];

  await game.webSocketMessage(s1, JSON.stringify({
    type: 'remove_player',
    payload: { playerId: 'user_1' }
  }));

  assert.equal(game.state.players.length, 1, 'لكل أحد أن ينسحب بنفسه');
  assert.equal(game.state.players[0].id, 'user_2');
  assert.equal(s1.sent.filter((m) => m.type === 'error').length, 0);
});

test('removing_a_member_without_id_is_rejected', async () => {
  const game = await setupGame([{ id: 'user_1', name: 'لاعب 1', score: 0 }]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];

  await game.webSocketMessage(s1, JSON.stringify({ type: 'remove_player' }));

  const error = s1.sent.find((m) => m.type === 'error');
  assert.equal(error.message, 'missing_ids');
  assert.equal(game.state.players.length, 1);
});

test('removing_a_non_player_is_silent', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'لاعب 1', score: 0 },
    { id: 'user_2', name: 'المالك', score: 0 }
  ]);
  const s2 = createMockSocket('user_2', true);
  game.getSockets = () => [s2];

  // متفرّج ليس في المباراة: الإزالة عملية ترميمية، وتكرارها ليس خطأ.
  await game.webSocketMessage(s2, JSON.stringify({
    type: 'remove_player',
    payload: { playerId: 'user_spectator' }
  }));

  assert.equal(game.state.players.length, 2);
  assert.equal(s2.sent.filter((m) => m.type === 'error').length, 0);
});

test('removing_the_last_player_returns_match_to_waiting', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'لاعب 1', score: 0 },
    { id: 'user_2', name: 'لاعب 2', score: 0 },
  ]);
  const s1 = createMockSocket('user_1', true);
  game.getSockets = () => [s1];

  await game.handleStartGame(s1, 'user_1', true, { questionCount: 5 });
  game.clearAllTimers();
  assert.equal(game.state.status, 'in_progress');
  game.state.players = [game.state.players[0]];

  await game.webSocketMessage(s1, JSON.stringify({
    type: 'remove_player',
    payload: { playerId: 'user_1' }
  }));

  // بلا لاعبين لا فائز يُعلَن ولا سؤال معلّق: تُعاد المباراة إلى الانتظار.
  assert.equal(game.state.players.length, 0);
  assert.equal(game.state.status, 'waiting');
  assert.equal(game.state.currentQuestion, null);
  assert.equal(game.state.paused, false);
  assert.equal(s1.sent.some((m) => m.type === 'game_stopped'), false);
  assert.equal(s1.sent.at(-1).state.status, 'waiting');
  game.clearAllTimers();
});

test('removing_a_member_leaves_the_sole_survivor_as_winner', async () => {
  const game = await setupGame([
    { id: 'user_1', name: 'لاعب 1', score: 0 },
    { id: 'user_2', name: 'المالك', score: 0 }
  ]);
  const s1 = createMockSocket('user_1', false);
  const s2 = createMockSocket('user_2', true);
  game.getSockets = () => [s1, s2];

  await game.handleStartGame(s2, 'user_2', true, { questionCount: 5 });
  game.clearAllTimers();

  await game.webSocketMessage(s2, JSON.stringify({
    type: 'remove_player',
    payload: { playerId: 'user_1' }
  }));

  // بقي لاعب واحد غير مُقصى ⇒ المباراة محسومة، ولا معنى لانتظار جولة.
  assert.equal(game.state.status, 'finished');
  assert.equal(game.state.winnerId, 'user_2');
  assert.equal(s1.sent.some((m) => m.type === 'match_won'), false);
  const won = s2.sent.find((m) => m.type === 'match_won');
  assert.ok(won, 'يجب بثّ match_won');
  assert.equal(won.winnerId, 'user_2');
  game.clearAllTimers();
});

test('malformed_protocol_messages_are_rejected_without_throwing', async () => {
  const game = await setupGame([]);
  const socket = createMockSocket('user_1');
  for (const value of [null, [], 8, {type:'start_game',payload:[]}]) {
    await game.webSocketMessage(socket, JSON.stringify(value));
    assert.equal(socket.sent.at(-1).message, 'invalid_json');
  }
});

test('bot_ban_cannot_remove_a_human', async () => {
  const game = await setupGame([{id:'human',name:'Human',score:4}]);
  const socket = createMockSocket('owner',true);
  await game.handleBanBot(socket,true,{botId:'human'});
  assert.equal(game.state.players[0].id,'human');
  assert.equal(socket.sent.at(-1).message,'bot_not_found');
});

test('bot_ban_is_locked_during_a_match', async () => {
  const game = await setupGame([{id:'bot',isBot:true,score:4}]);
  game.state.status='in_progress';
  const socket=createMockSocket('owner',true);
  await game.handleBanBot(socket,true,{botId:'bot'});
  assert.equal(game.state.players.length,1);
  assert.equal(socket.sent.at(-1).message,'bots_locked_during_match');
});

test('replacement_rejects_an_arbitrary_disconnected_identity', async () => {
  const game=await setupGame([{id:'old',score:5}]);
  const socket=createMockSocket('owner',true);
  game.getSockets=()=>[socket];
  await game.handleReplacePlayer(socket,true,{outgoingPlayerId:'old',incomingPlayerId:'fake'});
  assert.equal(game.state.players[0].id,'old');
});

test('replacing_a_bot_removes_its_bot_roster_entry', async () => {
  const game=await setupGame([{id:'bot',isBot:true,score:5}]);
  game.state.bots=[{...game.state.players[0]}];
  const owner=createMockSocket('owner',true);
  const incoming=createMockSocket('new',false,[{userId:'new',isListener:false}]);
  game.getSockets=()=>[owner,incoming];
  await game.handleReplacePlayer(owner,true,{outgoingPlayerId:'bot',incomingPlayerId:'new'});
  assert.equal(game.state.bots.length,0);
  assert.equal(game.state.scores.new,5);
});

test('answer_after_authoritative_deadline_is_not_scored_as_submitted', async () => {
  const game=await setupGame([{id:'p',score:5}]);
  game.state.status='in_progress';game.state.roundState='answering';
  game.state.totalRounds=3;game.state.currentRound=1;
  game.state.currentQuestion={answer:0};game.state.phaseDeadline=Date.now()-1;
  assert.equal(game.submitAnswerInternal('p',0),false);
  assert.equal(game.state.answers.p,undefined);
  assert.equal(game.state.players[0].score,4);
});

test('stale_evaluation_callback_cannot_score_while_paused', async () => {
  const game=await setupGame([{id:'p',score:5}]);
  game.state.status='paused';game.state.paused=true;game.state.roundState='answering';
  game.evaluateRound();
  assert.equal(game.state.players[0].score,5);
  assert.equal(game.state.roundState,'answering');
});

test('revealed_phase_pause_clears_timers_and_resume_rearms_transition', async () => {
  const game=await setupGame([{id:'p',score:5}]);
  const owner=createMockSocket('p',true);
  game.state.status='in_progress';game.state.roundState='revealed';
  game.state.phaseDeadline=Date.now()+2500;
  game.interRoundTimer=setTimeout(()=>assert.fail('paused transition ran'),1000);
  await game.handlePauseGame(owner,true);
  assert.equal(game.interRoundTimer,null);
  await game.handleResumeGame(owner,true);
  const delay=game.alarms.filter(Boolean).at(-1)-Date.now();
  assert.ok(delay>1000 && delay<=2500);
  game.clearAllTimers();
});

test('new_round_and_answers_are_durably_saved', async () => {
  const saved=new Map();
  const ctx={storage:{get:async k=>saved.get(k),put:async(k,v)=>saved.set(k,structuredClone(v)),setAlarm:async()=>{},deleteAlarm:async()=>{}}};
  const game=new ClashOfGeniusesMatchObject(ctx,{});game.isTest=true;
  await game.ensureState('r');game.state.players=[{id:'p',score:5},{id:'p2',score:5}];
  const owner=createMockSocket('p',true);game.getSockets=()=>[];
  await game.handleStartGame(owner,'p',true,{questionCount:5});
  assert.equal(saved.get('cogState').currentRound,1);
  game.submitAnswerInternal('p',0);
  await Promise.resolve();
  assert.equal(saved.get('cogState').answers.p,0);
  assert.ok(saved.get('cogState').phaseDeadline);
});

test('alarm_does_not_expire_a_newer_round_before_its_deadline', async () => {
  const game=await setupGame([{id:'p',score:5}]);
  game.state.status='in_progress';game.state.roundState='answering';
  game.state.phaseDeadline=Date.now()+10000;
  await game.alarm();
  assert.equal(game.state.roundState,'answering');
  assert.equal(game.state.players[0].score,5);
});

test('fractional_question_count_never_creates_fractional_scores', async () => {
  const game=await setupGame([{id:'p',score:0},{id:'p2',score:0}]);
  const owner=createMockSocket('p',true);
  await game.handleStartGame(owner,'p',true,{questionCount:7.5});
  assert.equal(game.state.totalRounds,10);
  assert.equal(game.state.players[0].score,4);
});

test('snapshots_expose_bans_but_never_an_answer_before_reveal', async () => {
  const game=await setupGame([{id:'p',score:5}]);
  game.state.bannedBots=[{id:'bot',isBot:true}];
  game.state.currentQuestion={id:'q',answer:1,translations:{ar:{prompt:'Q',options:['A','B','C']}}};
  game.state.roundState='answering';
  const socket=createMockSocket('p');game.sendSnapshot(socket);
  assert.equal(socket.sent.at(-1).state.bannedBots[0].id,'bot');
  assert.equal(socket.sent.at(-1).state.question.correctAnswerIndex,undefined);
});


test('rounds_add_five_seconds_reading_phase_before_answer_timer', async () => {
 const game15=await setupGame([{id:'p',score:0},{id:'p2',score:0}]);
 const pSocket=createMockSocket('p',true);
 game15.getSockets=()=>[pSocket];
 await game15.handleStartGame(pSocket,'p',true,{questionCount:10,roundDurationSeconds:15});
 assert.equal(game15.state.readingSeconds,5);
 assert.equal(game15.state.remainingSeconds,15);
 assert.ok(game15.remainingReadingSeconds()>=4 && game15.remainingReadingSeconds()<=5);
 assert.equal(game15.remainingTimeSeconds(),15);
 const newRound15=pSocket.sent.findLast(m=>m.type==='new_round');
 assert.equal(newRound15.readingSeconds,5);
 assert.equal(newRound15.durationSeconds,15);
 assert.equal(newRound15.answerBudgetSeconds,15);
 const deadlineDelta15=game15.state.phaseDeadline-Date.now();
 assert.ok(deadlineDelta15>=19000 && deadlineDelta15<=20500);

 // بعد انتهاء ثواني القراءة يبدأ عدّ مؤقت الإجابة الحقيقي من 15.
 game15.state.readingEndsAt=Date.now()-1200;
 game15.state.phaseDeadline=Date.now()+13800;
 assert.equal(game15.remainingReadingSeconds(),0);
 assert.equal(game15.remainingTimeSeconds(),14);

 // الإيقاف المؤقت أثناء القراءة يحفظ المتبقي من القراءة ومن الإجابة ويستأنفهما.
 game15.state.readingEndsAt=Date.now()+3500;
 game15.state.phaseDeadline=game15.state.readingEndsAt+15000;
 await game15.handlePauseGame(pSocket,true);
 assert.ok(game15.state.pausedReadingMs>2500);
 assert.equal(game15.remainingTimeSeconds(),15);
 await game15.handleResumeGame(pSocket,true);
 assert.ok(game15.remainingReadingSeconds()>=3);
 assert.equal(game15.remainingTimeSeconds(),15);
 game15.clearAllTimers();

 const game20=await setupGame([{id:'p',score:0},{id:'p2',score:0}]);
 await game20.handleStartGame(createMockSocket('p',true),'p',true,{questionCount:10,roundDurationSeconds:20});
 assert.equal(game20.state.readingSeconds,5);
 assert.equal(game20.state.remainingSeconds,20);
 const deadlineDelta20=game20.state.phaseDeadline-Date.now();
 assert.ok(deadlineDelta20>=24000 && deadlineDelta20<=25500);
 game20.clearAllTimers();
});

test('bot_kick_ban_and_unban_broadcast_distinct_events', async () => {
 const game=await setupGame([{id:'p',score:0}]);
 const owner=createMockSocket('p',true);
 game.getSockets=()=>[owner];
 await game.handleAddBot(owner,true,{difficulty:'normal',languageCode:'ar'});
 const firstBotId=game.state.bots[0].id;
 await game.handleRemoveBot(owner,true,{botId:firstBotId});
 assert.equal(owner.sent.at(-2).type,'bot_removed');
 await game.handleAddBot(owner,true,{difficulty:'hard',languageCode:'ar'});
 const secondBotId=game.state.bots[0].id;
 await game.handleBanBot(owner,true,{botId:secondBotId});
 assert.equal(owner.sent.at(-2).type,'bot_room_banned');
 await game.handleUnbanBot(owner,true,{botId:secondBotId});
 assert.equal(owner.sent.at(-2).type,'bot_room_unbanned');
 assert.ok(ClashOfGeniusesMatchObject.protocolServerMessages.includes('bot_room_banned'));
 assert.ok(ClashOfGeniusesMatchObject.protocolServerMessages.includes('bot_room_unbanned'));
 game.clearAllTimers();
});

test('three_lives_allow_elimination_before_the_final_question', async () => {
 const game=await setupGame([{id:'p',score:0},{id:'p2',score:0}]);
 const owner=createMockSocket('p',true);game.getSockets=()=>[owner];
 await game.handleStartGame(owner,'p',true,{questionCount:10});
 assert.equal(game.state.players[0].score,4);
 for(let i=0;i<4;i++){
  const q=game.state.currentQuestion;
  const wrong=(q.answer+1)%3;
  game.submitAnswerInternal('p2',wrong);
  game.submitAnswerInternal('p',wrong);
  if(i<3)game.startRound();
 }
 assert.equal(game.state.currentRound,4);
 assert.equal(game.state.status,'finished');
 assert.equal(game.state.winnerId,null);
 assert.equal(owner.sent.findLast(m=>m.type==='match_won').allEliminated,true);
});

test('spectators_cannot_submit_answers_or_receive_questions', async () => {
 const game=await setupGame([{id:'p',score:0},{id:'p2',score:0}]);
 const owner=createMockSocket('p',true),spectator=createMockSocket('s');
 game.getSockets=()=>[owner,spectator];
 await game.handleStartGame(owner,'p',true,{questionCount:10});
 assert.equal(spectator.sent.some(m=>m.type==='new_round'),false);
 await game.handleSubmitAnswer(spectator,'s',{questionId:game.state.currentQuestion.id,answerIndex:0});
 assert.equal(spectator.sent.at(-1).message,'not_an_active_player');
 assert.equal(game.state.answers.s,undefined);
});


test('spectator_wire_payloads_are_empty_across_rounds_pause_reconnect_and_finish', async () => {
 const game=await setupGame([{id:'p',score:0},{id:'p2',score:0}]);
 const owner=createMockSocket('p',true), spectator=createMockSocket('s');
 game.getSockets=()=>[owner,spectator];
 await game.handleStartGame(owner,'p',true,{questionCount:10});
 await game.handlePauseGame(owner,true);
 await game.handleResumeGame(owner,true);
 game.evaluateRound();
 await game.handleJoin(spectator,'s',false);
 game.sendSnapshot(owner);
 assert.ok(owner.sent.some(m=>m.type==='new_round' && m.question.prompt));
 assert.ok(owner.sent.some(m=>m.type==='round_result'));
 assert.ok(owner.sent.at(-1).state.question.correctAnswerIndex !== undefined);
 game.checkMatchFinished();
 await game.handleJoin(spectator,'s',false);
 for(const message of spectator.sent) {
   if (message.type === 'spectator_ambience') {
     // إشارات الأجواء تحمل مرحلةً وتوقيتًا فقط، بلا أي محتوى من المباراة.
     for(const key of Object.keys(message))
       assert.ok(['type','phase','remainingSeconds'].includes(key),key);
     continue;
   }
   assert.equal(message.type,'snapshot');
   assert.equal(message.state.status,'waiting');
   assert.equal(message.state.isSpectator,true);
   for(const key of ['question','myAnswer','winnerId','scores','currentRound','roundState','remainingSeconds','readingSeconds'])
     assert.equal(key in message.state,false,key);
 }
 game.clearAllTimers();
});

test('spectator_ambience_cues_carry_phase_and_timing_only', async () => {
 const game=await setupGame([{id:'p',score:0},{id:'p2',score:0}]);
 const owner=createMockSocket('p',true), spectator=createMockSocket('s');
 game.getSockets=()=>[owner,spectator];
 await game.handleStartGame(owner,'p',true,{questionCount:10});
 const cues=spectator.sent.filter(m=>m.type==='spectator_ambience');
 assert.ok(cues.some(m=>m.phase==='game_started'));
 const roundCue=cues.find(m=>m.phase==='round_started');
 assert.ok(roundCue);
 assert.ok(roundCue.remainingSeconds>0);
 // لا يصل أي محتوى: لا سؤال ولا خيارات ولا إجابات ولا نقاط ولا فائز.
 assert.equal(spectator.sent.some(m=>m.type!=='snapshot'&&m.type!=='spectator_ambience'),false);
 for(const message of spectator.sent) {
   const json=JSON.stringify(message);
   assert.equal(json.includes('prompt'),false);
   assert.equal(json.includes('options'),false);
   assert.equal(json.includes('scores'),false);
   assert.equal(json.includes('winnerId'),false);
   assert.equal(json.includes('correctAnswerIndex'),false);
 }
 const lastCue=()=>spectator.sent.findLast(m=>m.type==='spectator_ambience');
 await game.handlePauseGame(owner,true);
 assert.equal(lastCue().phase,'paused');
 await game.handleResumeGame(owner,true);
 assert.equal(lastCue().phase,'resumed');
 assert.ok(lastCue().remainingSeconds>0);
 game.evaluateRound();
 assert.equal(lastCue().phase,'round_ended');
 // إنهاء المباراة بإقصاء جميع المتسابقين ليُبثّ match_won فعلًا (4 أرواح لـ 10 أسئلة).
 game.startRound();
 for(let i=0;i<3;i++){
   const q=game.state.currentQuestion;
   const wrong=(q.answer+1)%3;
   game.submitAnswerInternal('p2',wrong);
   game.submitAnswerInternal('p',wrong);
   if(i<2)game.startRound();
 }
 assert.equal(game.state.status,'finished');
 const finishCue=lastCue();
 assert.equal(finishCue.type,'spectator_ambience');
 assert.equal(finishCue.phase,'match_finished');
 assert.equal('winnerId' in finishCue,false);
 // أحداث الإجابات والإقصاء لا تصل للمتفرّج إطلاقًا، حتى كإشارة أجواء.
 assert.equal(spectator.sent.some(m=>m.type==='answer_submitted'||m.type==='player_eliminated'||m.type==='player_replaced'),false);
 assert.equal(spectator.sent.filter(m=>m.type==='spectator_ambience').some(m=>m.phase==='answer_submitted'),false);
 // لقطة المتفرّج وسط مباراة تحمل الأجواء فقط بلا محتوى.
 await game.handleJoin(spectator,'s',false);
 const snap=spectator.sent.at(-1);
 assert.equal(snap.state.isSpectator,true);
 assert.equal('question' in snap.state,false);
 game.clearAllTimers();
});

test('pre_match_spectator_role_removes_all_of_the_users_sockets_from_match_feed', async () => {
 const game=await setupGame([{id:'p',score:0},{id:'p2',score:0},{id:'s',score:0}]);
 const owner=createMockSocket('p',true), spectator=createMockSocket('s'), second=createMockSocket('s');
 game.getSockets=()=>[owner,spectator,second];
 await game.handleSetSpectator(spectator,false,{spectator:true});
 spectator.sent.length=0;second.sent.length=0;
 await game.handleStartGame(owner,'p',true,{questionCount:10});
 for(const socket of [spectator,second]) {
   assert.ok(socket.sent.length>0);
   assert.ok(socket.sent.every(m=>
     (m.type==='snapshot' && !('question' in m.state)) ||
     m.type==='spectator_ambience'));
 }
});

test('late_joiners_get_no_match_content_but_eliminated_contestants_keep_it', async () => {
 const game=await setupGame([{id:'p',score:0},{id:'e',score:0}]);
 const owner=createMockSocket('p',true), eliminated=createMockSocket('e'), late=createMockSocket('late');
 game.getSockets=()=>[owner,eliminated,late];
 await game.handleStartGame(owner,'p',true,{questionCount:10});
 game.state.players[1].eliminated=true;
 game.sendSnapshot(eliminated);
 assert.ok(eliminated.sent.at(-1).state.question.prompt);
 game.handleMemberConnect('late',false,[{userId:'late',isListener:false}]);
 await game.handleJoin(late,'late',false);
 assert.equal(late.sent.at(-1).state.isSpectator,true);
 assert.equal('question' in late.sent.at(-1).state,false);
});


test('pre_match_reconnect_reconciles_listener_role_before_sending_a_snapshot', async () => {
 const game=await setupGame([{id:'p',score:0},{id:'p2',score:0},{id:'s',score:0}]);
 const owner=createMockSocket('p',true), spectator=createMockSocket('s');
 game.getSockets=()=>[owner,spectator];
 game.handleMemberConnect('s',false,[{userId:'s',isListener:true}]);
 await game.handleStartGame(owner,'p',true,{questionCount:10});
 assert.equal(game.state.players.some(p=>p.id==='s'),false);
 assert.ok(spectator.sent.every(m=>
   (m.type==='snapshot' && !('question' in m.state)) ||
   m.type==='spectator_ambience'));
});

test('solo_player_cannot_start_without_bot_or_second_player', async () => {
  const game = await setupGame([{ id: 'owner_1', name: 'المالك', score: 0 }]);
  const owner = createMockSocket('owner_1', true);
  game.getSockets = () => [owner];

  await game.handleStartGame(owner, 'owner_1', true, { questionCount: 10 });

  assert.equal(game.state.status, 'waiting');
  assert.equal(owner.sent.at(-1).type, 'error');
  assert.equal(owner.sent.at(-1).message, 'minimum_two_players_required');
  game.clearAllTimers();
});

test('owner_plus_one_bot_can_start_match', async () => {
  const game = await setupGame([{ id: 'owner_1', name: 'المالك', score: 0 }]);
  const owner = createMockSocket('owner_1', true);
  game.getSockets = () => [owner];

  await game.handleAddBot(owner, true, { difficulty: 'normal', languageCode: 'ar' });
  await game.handleStartGame(owner, 'owner_1', true, { questionCount: 10 });

  assert.equal(game.state.status, 'in_progress');
  assert.equal(game.state.players.length, 2);
  game.clearAllTimers();
});

test('more_than_four_active_players_cannot_start_without_spectator', async () => {
  const game = await setupGame([
    { id: 'u1', name: '1', score: 0 },
    { id: 'u2', name: '2', score: 0 },
    { id: 'u3', name: '3', score: 0 },
    { id: 'u4', name: '4', score: 0 },
    { id: 'u5', name: '5', score: 0 },
  ]);
  const owner = createMockSocket('u1', true);
  game.getSockets = () => [owner];

  await game.handleStartGame(owner, 'u1', true, { questionCount: 10 });

  assert.equal(game.state.status, 'waiting');
  assert.equal(owner.sent.at(-1).type, 'error');
  assert.equal(owner.sent.at(-1).message, 'too_many_players_without_spectator');
  game.clearAllTimers();
});

test('scaled_lives_and_four_streak_comeback', async () => {
  assert.equal(COMEBACK_STREAK_TARGET, 4);
  for (const [rounds, expectedLives] of [
    [10, 4],
    [15, 5],
    [20, 6],
    [25, 7],
    [30, 8],
  ]) {
    assert.equal(startingLivesForQuestionCount(rounds), expectedLives);
    const g = await setupGame([
      { id: 'u1', name: '1', score: 0 },
      { id: 'u2', name: '2', score: 0 },
    ]);
    const o = createMockSocket('u1', true);
    g.getSockets = () => [o];
    await g.handleStartGame(o, 'u1', true, { questionCount: rounds });
    assert.equal(g.state.startingLives, expectedLives);
    assert.equal(g.state.players[0].score, expectedLives);
    g.clearAllTimers();
  }

  const game = await setupGame([
    { id: 'u1', name: 'أحمد', score: 0 },
    { id: 'u2', name: 'سارة', score: 0 },
  ]);
  const owner = createMockSocket('u1', true);
  game.getSockets = () => [owner];
  await game.handleStartGame(owner, 'u1', true, { questionCount: 10 });
  assert.equal(game.state.scores.u1, 4);

  // يخطئ u1 مرتين (4 → 3 → 2)، بينما u2 يجيب صح دائمًا فيبقى 4 دون تجاوز السقف.
  for (let i = 0; i < 2; i += 1) {
    const q = game.state.currentQuestion;
    game.submitAnswerInternal('u2', q.answer);
    game.submitAnswerInternal('u1', (q.answer + 1) % 3);
    game.startRound();
  }
  assert.equal(game.state.scores.u1, 2);
  assert.equal(game.state.scores.u2, 4);
  assert.equal(game.state.streaks.u1, 0);

  // يجيب u1 الآن 4 إجابات صحيحة متتالية داخل الجولات العادية (الجولات 3..6) ← يستعيد +1 روح!
  for (let i = 0; i < 4; i += 1) {
    const q = game.state.currentQuestion;
    game.submitAnswerInternal('u2', q.answer);
    game.submitAnswerInternal('u1', q.answer);
    if (i < 3) game.startRound();
  }
  assert.equal(game.state.scores.u1, 3, 'بعد 4 إجابات صحيحة متتالية يستعيد +1 روح');
  assert.equal(game.state.scores.u2, 4, 'من هو بكامل أرواحه لا يتجاوز رصيد البداية');
  assert.equal(game.state.streaks.u1, 0, 'تُصفَّر السلسلة بعد العودة لفرصة لاحقة');
  const comebackMsg = owner.sent.findLast((m) => m.type === 'round_result');
  assert.equal(comebackMsg.comebacks.length, 1);
  assert.equal(comebackMsg.comebacks[0].playerId, 'u1');
  game.clearAllTimers();
});

test('tied_configured_rounds_enter_decider_until_sole_winner', async () => {
  const game = await setupGame([
    { id: 'u1', name: 'أحمد', score: 0 },
    { id: 'u2', name: 'سارة', score: 0 },
    { id: 'u3', name: 'كريم', score: 0 },
  ]);
  const owner = createMockSocket('u1', true);
  game.getSockets = () => [owner];
  await game.handleStartGame(owner, 'u1', true, { questionCount: 10 });

  // يخطئ الثلاثة في 1 و2 (4→2) ثم 3 صح ثم يخطئون في 6 (2→1) ثم 4 صح متتالية (7..10) فتعيد لهم العودة (+1) إلى 2-2-2!
  for (let r = 1; r <= 10; r += 1) {
    const q = game.state.currentQuestion;
    const isWrong = r === 1 || r === 2 || r === 6;
    const ans = isWrong ? (q.answer + 1) % 3 : q.answer;
    game.submitAnswerInternal('u3', ans);
    game.submitAnswerInternal('u2', ans);
    game.submitAnswerInternal('u1', ans);
    if (r < 10) game.startRound();
  }

  assert.equal(game.state.currentRound, 10);
  assert.equal(game.state.scores.u1, 2);
  assert.equal(game.state.scores.u2, 2);
  assert.equal(game.state.scores.u3, 2);
  assert.equal(game.state.status, 'in_progress', 'لا يجوز الانتهاء بالتعادل 2-2-2');
  assert.equal(game.state.isDeciderPhase, true);
  assert.equal(owner.sent.findLast((m) => m.type === 'round_result').deciderStarted, true);

  // جولة الحسم 11..14 (4 إجابات صحيحة متتالية للثلاثة): تعطيل استعادة الأرواح، تبقى الأرواح 2-2-2.
  for (let r = 11; r <= 14; r += 1) {
    game.startRound();
    const q = game.state.currentQuestion;
    game.submitAnswerInternal('u3', q.answer);
    game.submitAnswerInternal('u2', q.answer);
    game.submitAnswerInternal('u1', q.answer);
  }
  assert.equal(game.state.scores.u1, 2, 'العودة معطّلة في جولات الحسم');
  assert.equal(game.state.scores.u2, 2);
  assert.equal(game.state.scores.u3, 2);
  assert.equal(game.state.status, 'in_progress');

  // الجولة 15: u2 و u3 يخطئان المرة الأولى (2 → 1) — لا يُقصيان بعد وتستمر المباراة.
  game.startRound();
  let q = game.state.currentQuestion;
  game.submitAnswerInternal('u3', (q.answer + 1) % 3);
  game.submitAnswerInternal('u2', (q.answer + 1) % 3);
  game.submitAnswerInternal('u1', q.answer);
  assert.equal(game.state.scores.u2, 1);
  assert.equal(game.state.scores.u3, 1);
  assert.equal(game.state.status, 'in_progress', 'مع روح متبقية تستمر جولة الحسم');

  // الجولة 16: u2 و u3 يخطئان للمرة الثانية (1 → 0 إقصاء) ← u1 يفوز وحده!
  game.startRound();
  q = game.state.currentQuestion;
  game.submitAnswerInternal('u3', (q.answer + 1) % 3);
  game.submitAnswerInternal('u2', (q.answer + 1) % 3);
  game.submitAnswerInternal('u1', q.answer);
  assert.equal(game.state.status, 'finished');
  assert.equal(game.state.winnerId, 'u1');
  game.clearAllTimers();
});

test('decider_disables_comeback_and_prevents_tie_past_100_questions', async () => {
  const game = await setupGame([
    { id: 'u1', name: 'أحمد', score: 0 },
    { id: 'u2', name: 'سارة', score: 0 },
  ]);
  const owner = createMockSocket('u1', true);
  game.getSockets = () => [owner];
  await game.handleStartGame(owner, 'u1', true, { questionCount: 10 });

  // يهبطان إلى روح واحدة لكل منهما (أخطاء في 1 و4 و7 ← 1/4، وسلسلة 3 في 8..10) ثم 110+ جولة متتالية دون عودة أو تعادل.
  for (let r = 1; r <= 120; r += 1) {
    if (r > 1) game.startRound();
    const q = game.state.currentQuestion;
    const wrong = r === 1 || r === 4 || r === 7;
    const ans = wrong ? (q.answer + 1) % 3 : q.answer;
    game.submitAnswerInternal('u2', ans);
    game.submitAnswerInternal('u1', ans);
  }

  assert.equal(game.state.currentRound, 120);
  assert.equal(game.state.status, 'in_progress');
  assert.equal(game.state.scores.u1, 1);
  assert.equal(game.state.scores.u2, 1);

  // في جولة الحسم 121: إن أخطآ معًا عند آخر روح (1-1) يُمنع التعادل بالانهيار وتبقى لكل منهما روح.
  game.startRound();
  let q = game.state.currentQuestion;
  game.submitAnswerInternal('u2', (q.answer + 1) % 3);
  game.submitAnswerInternal('u1', (q.answer + 1) % 3);
  assert.equal(game.state.status, 'in_progress');
  assert.equal(game.state.scores.u1, 1);
  assert.equal(game.state.scores.u2, 1);
  assert.equal(owner.sent.findLast((m) => m.type === 'round_result').deciderClashSurvived, true);

  // الجولة 122: يحسمها u2 بإجابة صحيحة وخطأ u1.
  game.startRound();
  q = game.state.currentQuestion;
  game.submitAnswerInternal('u2', q.answer);
  game.submitAnswerInternal('u1', (q.answer + 1) % 3);
  assert.equal(game.state.status, 'finished');
  assert.equal(game.state.winnerId, 'u2');
  game.clearAllTimers();
});

test('teams_requires_four_players_and_valid_teammate', async () => {
  const game = await setupGame([
    { id: 'u1', name: 'أحمد', score: 0 },
    { id: 'u2', name: 'سالم', score: 0 },
    { id: 'u3', name: 'كريم', score: 0 },
  ]);
  const s1 = createMockSocket('u1', true);
  const s2 = createMockSocket('u2', false);
  const s3 = createMockSocket('u3', false);
  game.getSockets = () => [s1, s2, s3];

  await game.handleStartGame(s1, 'u1', true, {
    category: 'finance',
    questionCount: 10,
    roundDurationSeconds: 15,
    teamMode: 'teams',
    teammateId: 'u2',
  });
  assert.equal(s1.sent.at(-1).type, 'error');
  assert.equal(s1.sent.at(-1).message, 'team_requires_four_contestants');
  assert.equal(game.state.status, 'waiting');

  const s4 = createMockSocket('u4', false);
  game.state.players.push({ id: 'u4', name: 'سارة', score: 0 });
  game.getSockets = () => [s1, s2, s3, s4];

  await game.handleStartGame(s1, 'u1', true, {
    category: 'finance',
    questionCount: 10,
    roundDurationSeconds: 15,
    teamMode: 'teams',
    teammateId: 'u1',
  });
  assert.equal(s1.sent.at(-1).type, 'error');
  assert.equal(s1.sent.at(-1).message, 'invalid_team_setup');

  await game.handleStartGame(s1, 'u1', true, {
    category: 'finance',
    questionCount: 10,
    roundDurationSeconds: 15,
    teamMode: 'teams',
    teammateId: 'u2',
  });
  assert.equal(game.state.status, 'in_progress');
  assert.equal(game.state.teamMode, 'teams');
  assert.deepEqual(game.state.teams[0].memberIds, ['u1', 'u2']);
  assert.deepEqual(game.state.teams[1].memberIds, ['u3', 'u4']);
  assert.equal(game.state.teams[0].score, 4);
  assert.equal(game.state.teams[1].score, 4);
  game.clearAllTimers();
});

test('teams_cross_rotation_and_hides_questions_from_bench_teammates', async () => {
  const game = await setupGame([
    { id: 'u1', name: 'أنا', score: 0 },
    { id: 'u2', name: 'أحمد', score: 0 },
    { id: 'u3', name: 'كريم', score: 0 },
    { id: 'u4', name: 'سارة', score: 0 },
  ]);
  const s1 = createMockSocket('u1', true);
  const s2 = createMockSocket('u2', false);
  const s3 = createMockSocket('u3', false);
  const s4 = createMockSocket('u4', false);
  game.getSockets = () => [s1, s2, s3, s4];

  await game.handleStartGame(s1, 'u1', true, {
    category: 'finance',
    questionCount: 10,
    roundDurationSeconds: 15,
    teamMode: 'teams',
    teammateId: 'u2',
  });

  // الجولة 1: u1 × u3 (الزميلان u2 و u4 منتظران بلا سؤال ولا مؤقت).
  assert.deepEqual(game.state.activePairIds, ['u1', 'u3']);
  const r1ActiveMsg = s1.sent.findLast((m) => m.type === 'new_round');
  const r1BenchMsg = s2.sent.findLast((m) => m.type === 'new_round');
  const r1BenchSnap = s2.sent.findLast((m) => m.type === 'snapshot');
  assert.equal(r1ActiveMsg.isTurnActive, true);
  assert.ok(r1ActiveMsg.question && r1ActiveMsg.question.options.length === 3);
  assert.ok(r1ActiveMsg.durationSeconds > 0);
  assert.equal(r1BenchMsg.isTurnActive, false);
  assert.equal(r1BenchMsg.question, null);
  assert.equal(r1BenchMsg.durationSeconds, 0);
  assert.equal(r1BenchSnap.state.isTurnActive, false);
  assert.equal(r1BenchSnap.state.question, null);
  assert.equal(r1BenchSnap.state.myAnswer, null);

  // إجابة اللاعب المنتظر تُرفض برمز not_your_turn.
  await game.handleSubmitAnswer(s2, 'u2', {
    questionId: game.state.currentQuestion.id,
    answerIndex: 0,
  });
  assert.equal(s2.sent.at(-1).type, 'error');
  assert.equal(s2.sent.at(-1).message, 'not_your_turn');
  assert.equal(game.state.answers.u2, undefined);

  // إعادة الاتصال للزميل المنتظر تبقي السؤال مخفياً.
  game.sendSnapshot(s2, 'u2');
  const reconnectSnap = s2.sent.at(-1).state;
  assert.equal(reconnectSnap.isTurnActive, false);
  assert.equal(reconnectSnap.question, null);

  // حسم الجولات 1 إلى 5 والتحقق من التناوب المتقاطع الكامل A1×B1 -> A2×B2 -> A1×B2 -> A2×B1 -> A1×B1.
  const expectedPairs = [
    ['u1', 'u3'],
    ['u2', 'u4'],
    ['u1', 'u4'],
    ['u2', 'u3'],
    ['u1', 'u3'],
  ];
  for (let i = 0; i < expectedPairs.length; i += 1) {
    if (i > 0) game.startRound();
    assert.deepEqual(game.state.activePairIds, expectedPairs[i]);
    const [dA, dB] = expectedPairs[i];
    const q = game.state.currentQuestion;
    game.submitAnswerInternal(dA, q.answer);
    game.submitAnswerInternal(dB, q.answer);
  }
  game.clearAllTimers();
});

test('teams_shared_lives_four_streak_comeback_and_decider_no_tie', async () => {
  const game = await setupGame([
    { id: 'u1', name: 'أنا', score: 0 },
    { id: 'u2', name: 'أحمد', score: 0 },
    { id: 'u3', name: 'كريم', score: 0 },
    { id: 'u4', name: 'سارة', score: 0 },
  ]);
  const s1 = createMockSocket('u1', true);
  const s2 = createMockSocket('u2', false);
  const s3 = createMockSocket('u3', false);
  const s4 = createMockSocket('u4', false);
  game.getSockets = () => [s1, s2, s3, s4];

  await game.handleStartGame(s1, 'u1', true, {
    category: 'finance',
    questionCount: 10,
    roundDurationSeconds: 15,
    teamMode: 'teams',
    teammateId: 'u2',
  });

  // الجولة 1 (u1×u3): خطأ للفريقين (4→3 لكليهما).
  let q = game.state.currentQuestion;
  game.submitAnswerInternal('u1', (q.answer + 1) % 3);
  game.submitAnswerInternal('u3', (q.answer + 1) % 3);
  assert.equal(game.state.teams[0].score, 3);
  assert.equal(game.state.teams[1].score, 3);
  assert.equal(game.state.scores.u2, 3);

  // الجولات 2..5: 4 إجابات صحيحة متتالية للفريق الأول (عودة 3→4)، والفريق الثاني يخطئ في 2 (3→2) ثم يصيب 3..6 ليصل إلى 3.
  for (let r = 2; r <= 5; r += 1) {
    game.startRound();
    q = game.state.currentQuestion;
    const [dA, dB] = game.state.activePairIds;
    game.submitAnswerInternal(dA, q.answer);
    game.submitAnswerInternal(dB, r === 2 ? (q.answer + 1) % 3 : q.answer);
  }
  assert.equal(game.state.teams[0].score, 4);
  assert.equal(game.state.teams[0].streak, 0);
  const r5Result = s1.sent.findLast((m) => m.type === 'round_result');
  assert.equal(r5Result.comebacks.length, 1);
  assert.equal(r5Result.comebacks[0].teamId, 'team_one');

  // الجولة 6: الفريق الثاني يكمل سلسلته 4 ويعود (2→3)، والفريق الأول يبقى مسقوفاً عند 4.
  game.startRound();
  q = game.state.currentQuestion;
  game.submitAnswerInternal(game.state.activePairIds[0], q.answer);
  game.submitAnswerInternal(game.state.activePairIds[1], q.answer);
  assert.equal(game.state.teams[0].score, 4);
  assert.equal(game.state.teams[1].score, 3);

  // الجولات 7..10: ينتهيان متعادلين 2-2 (دون استعادة زيادة) فينتقلان لجولات الحسم.
  for (let r = 7; r <= 10; r += 1) {
    game.startRound();
    q = game.state.currentQuestion;
    const [dA, dB] = game.state.activePairIds;
    const ansA = r === 7 || r === 10 ? (q.answer + 1) % 3 : q.answer;
    const ansB = r === 9 ? (q.answer + 1) % 3 : q.answer;
    game.submitAnswerInternal(dA, ansA);
    game.submitAnswerInternal(dB, ansB);
  }
  assert.equal(game.state.teams[0].score, 2);
  assert.equal(game.state.teams[1].score, 2);
  assert.equal(game.state.isDeciderPhase, true);
  assert.equal(game.state.status, 'in_progress');
  assert.equal(s1.sent.findLast((m) => m.type === 'round_result').deciderStarted, true);

  // جولة الحسم 11: هبوط متزامن من 2-2 إلى 1-1.
  game.startRound();
  q = game.state.currentQuestion;
  game.submitAnswerInternal(game.state.activePairIds[0], (q.answer + 1) % 3);
  game.submitAnswerInternal(game.state.activePairIds[1], (q.answer + 1) % 3);
  assert.equal(game.state.teams[0].score, 1);
  assert.equal(game.state.teams[1].score, 1);

  // جولة الحسم 12 عند 1-1: لو أخطآ معاً لا تعادل وتبقى روح لكل فريق.
  game.startRound();
  q = game.state.currentQuestion;
  game.submitAnswerInternal(game.state.activePairIds[0], (q.answer + 1) % 3);
  game.submitAnswerInternal(game.state.activePairIds[1], (q.answer + 1) % 3);
  assert.equal(game.state.status, 'in_progress');
  assert.equal(game.state.teams[0].score, 1);
  assert.equal(game.state.teams[1].score, 1);
  assert.equal(
    s1.sent.findLast((m) => m.type === 'round_result').deciderClashSurvived,
    true,
  );

  // جولة الحسم 13: يفوز الفريق الأول رسمياً بلا تعادل.
  game.startRound();
  q = game.state.currentQuestion;
  game.submitAnswerInternal(game.state.activePairIds[0], q.answer);
  game.submitAnswerInternal(game.state.activePairIds[1], (q.answer + 1) % 3);
  assert.equal(game.state.status, 'finished');
  assert.equal(game.state.winnerTeamId, 'team_one');
  const wonMsg = s1.sent.findLast((m) => m.type === 'match_won');
  assert.equal(wonMsg.winnerTeamId, 'team_one');
  assert.deepEqual(wonMsg.winnerMemberIds, ['u1', 'u2']);
  game.clearAllTimers();
});

test('teams_with_bots_and_member_removal_or_replacement', async () => {
  const game = await setupGame([
    { id: 'u1', name: 'أحمد', score: 0 },
    { id: 'u2', name: 'سالم', score: 0 },
  ]);
  const s1 = createMockSocket('u1', true);
  const s2 = createMockSocket('u2', false);
  game.getSockets = () => [s1, s2];

  await game.handleAddBot(s1, true, { difficulty: 'hard', languageCode: 'ar' });
  await game.handleAddBot(s1, true, { difficulty: 'normal', languageCode: 'ar' });
  assert.equal(game.state.players.length, 4);

  const bot1 = game.state.bots[0];
  await game.handleStartGame(s1, 'u1', true, {
    category: 'finance',
    questionCount: 10,
    roundDurationSeconds: 15,
    teamMode: 'teams',
    teammateId: bot1.id,
  });
  assert.equal(game.state.status, 'in_progress');
  assert.deepEqual(game.state.teams[0].memberIds, ['u1', bot1.id]);

  // خروج اللاعب u1 أثناء دوره يحوّل البوت الزميل فوراً ليتولّى الدور بدلاً من تعليق الجولة.
  await game.applyMemberRemoval('u1');
  assert.equal(game.state.status, 'in_progress');
  assert.ok(game.state.activePairIds.includes(bot1.id));

  // استبدال اللاعب u2 بعضو بديل u5 يرث مقعده في الفريق الثاني ورصيد فريقه.
  const subSocket = createMockSocket('u5', false, [{ userId: 'u5', isListener: false }]);
  s2.serializeAttachment({
    uid: 'u2',
    isOwner: true,
    roomId: 'room_cog_123',
    roomMembers: [{ userId: 'u5', isListener: false }],
    languageCode: 'ar',
  });
  game.getSockets = () => [s2, subSocket];
  await game.handleReplacePlayer(s2, true, {
    outgoingPlayerId: 'u2',
    incomingPlayerId: 'u5',
    incomingPlayerName: 'بديل',
  });
  assert.ok(game.state.teams[1].memberIds.includes('u5'));
  assert.equal(
    activePairForCogRound(game.state.teams, 2, game.state.players).includes(bot1.id),
    true,
  );
  game.clearAllTimers();
});

test('finance_questions_follow_each_players_app_language_and_join_updates_it', async () => {
  // 1) الموجّه يمرّر ترويسة X-GamePlanet-Language من العميل إلى كائن اللعبة.
  const captured = [];
  const req = new Request('https://gameplanet.test/v1/clash-of-geniuses/room_cog_123', {
    method: 'GET',
    headers: {
      Upgrade: 'websocket',
      Authorization: 'Bearer fake-token',
      'X-GamePlanet-Language': 'en',
    },
  });
  const routeRes = await handleGameRoute(
    req,
    createEnv(captured),
    new URL('https://gameplanet.test/v1/clash-of-geniuses/room_cog_123'),
    createShared({ membership: { configured: true, isMember: true } }),
  );
  assert.equal(routeRes.status, 200);
  assert.equal(captured[0].headers.get('X-GamePlanet-Language'), 'en');

  // 2) في مجال المالية: يحصل المتسابق الإنجليزي على أسئلة المالية بالإنجليزية
  // بينما يحصل المتسابق العربي على السؤال نفسه بالعربية.
  const game = await setupGame([
    { id: 'u_ar', name: 'أحمد', score: 0 },
    { id: 'u_en', name: 'Sam', score: 0 },
  ]);
  const sAr = createMockSocket('u_ar', true);
  const sEn = createMockSocket('u_en', false);
  game.getSockets = () => [sAr, sEn];

  await game.webSocketMessage(
    sEn,
    JSON.stringify({ type: 'join', payload: { languageCode: 'en' } }),
  );
  await game.handleStartGame(sAr, 'u_ar', true, {
    category: 'finance',
    targetLanguage: 'ar',
    questionCount: 10,
    roundDurationSeconds: 15,
  });

  const roundAr = sAr.sent.findLast((m) => m.type === 'new_round');
  const roundEn = sEn.sent.findLast((m) => m.type === 'new_round');
  assert.equal(roundAr.question.id, roundEn.question.id);
  assert.match(roundAr.question.prompt, /[\u0600-\u06FF]/);
  assert.equal(/[\u0600-\u06FF]/.test(roundEn.question.prompt), false);
  assert.equal(/[\u0600-\u06FF]/.test(roundEn.question.options.join(' ')), false);

  // 3) تغيير لغة العميل وإرسال join يحدّث اللغة ويُرسل snapshot فورياً باللغة الجديدة.
  await game.webSocketMessage(
    sAr,
    JSON.stringify({ type: 'join', payload: { languageCode: 'fr' } }),
  );
  const snapFr = sAr.sent.findLast((m) => m.type === 'snapshot');
  assert.equal(snapFr.state.question.id, roundEn.question.id);
  assert.equal(/[\u0600-\u06FF]/.test(snapFr.state.question.prompt), false);
  game.clearAllTimers();
});

test('psychology_category_has_2000_balanced_questions_in_all_4_languages_and_works_via_assets_or_node', async () => {
  const fs = await import('node:fs');
  const path = await import('node:path');
  const { CATEGORY_BANKS, CATEGORY_IDS, getQuestionBank, loadQuestionBank } = await import(
    '../../../src/imported_games/clash-of-geniuses/categories_registry.js'
  );
  assert.ok(CATEGORY_IDS.includes('psychology'));

  const bank = getQuestionBank('psychology');
  assert.equal(bank.length, 2000);
  for (const item of bank) {
    assert.ok(typeof item.id === 'string' && item.id.startsWith('psy_'));
    assert.ok(Number.isInteger(item.a) && item.a >= 0 && item.a <= 2);
    for (const lang of ['ar', 'en', 'fr', 'es']) {
      const entry = item.t?.[lang];
      assert.ok(Array.isArray(entry) && entry.length === 2, `missing ${lang} tuple on ${item.id}`);
      assert.ok(typeof entry[0] === 'string' && entry[0].trim().length > 0, `empty ${lang} q on ${item.id}`);
      assert.ok(Array.isArray(entry[1]) && entry[1].length === 3, `bad options len on ${item.id}`);
      assert.equal(new Set(entry[1]).size, 3, `duplicate options on ${item.id} (${lang})`);
    }
  }

  // التحقق من توازن المستويات الأربع (500 لكل مستوى) في ملفات المصدر الأربعة
  for (const fname of ['arabic.json', 'english.json', 'french.json', 'spanish.json']) {
    const srcPath = path.resolve(process.cwd(), '..', 'questions', 'psychology', fname);
    if (fs.existsSync(srcPath)) {
      const parsed = JSON.parse(fs.readFileSync(srcPath, 'utf8'));
      const byDiff = { easy: 0, medium: 0, hard: 0, expert: 0 };
      for (const q of parsed) byDiff[q.difficulty] = (byDiff[q.difficulty] || 0) + 1;
      assert.deepEqual(byDiff, { easy: 500, medium: 500, hard: 500, expert: 500 }, `${fname} tier counts`);
    }
  }

  // محاكاة تحميل بنك علم النفس من Cloudflare Static Assets (env.ASSETS.fetch) في بيئة العمل
  CATEGORY_BANKS.psychology = null;
  const fetchedUrls = [];
  const fakeAssetsEnv = {
    ASSETS: {
      fetch: async (req) => {
        fetchedUrls.push(req.url);
        return new Response(JSON.stringify(bank), {
          status: 200,
          headers: { 'content-type': 'application/json' },
        });
      },
    },
  };
  const viaAssets = await loadQuestionBank('psychology', fakeAssetsEnv);
  assert.equal(viaAssets.length, 2000);
  assert.deepEqual(fetchedUrls, ['https://assets.local/cog_banks/psychology.json']);

  // بدء مباراة بمجال علم النفس وإرسال السؤال للّاعب العربي بالعربية وللإسباني بالإسبانية وللفرنسي بالفرنسية
  const game = await setupGame([
    { id: 'u_ar', name: 'أحمد', score: 0 },
    { id: 'u_es', name: 'Carlos', score: 0 },
    { id: 'u_fr', name: 'Claire', score: 0 },
  ]);
  game.env = fakeAssetsEnv;
  const sAr = createMockSocket('u_ar', true);
  const sEs = createMockSocket('u_es', false);
  const sFr = createMockSocket('u_fr', false);
  game.getSockets = () => [sAr, sEs, sFr];

  await game.webSocketMessage(sEs, JSON.stringify({ type: 'join', payload: { languageCode: 'es' } }));
  await game.webSocketMessage(sFr, JSON.stringify({ type: 'join', payload: { languageCode: 'fr' } }));
  await game.handleStartGame(sAr, 'u_ar', true, {
    category: 'psychology',
    targetLanguage: 'ar',
    questionCount: 10,
    roundDurationSeconds: 15,
  });

  assert.equal(game.state.category, 'psychology');
  const rAr = sAr.sent.findLast((m) => m.type === 'new_round');
  const rEs = sEs.sent.findLast((m) => m.type === 'new_round');
  const rFr = sFr.sent.findLast((m) => m.type === 'new_round');
  assert.equal(rAr.question.id, rEs.question.id);
  assert.equal(rAr.question.id, rFr.question.id);
  assert.match(rAr.question.prompt, /[\u0600-\u06FF]/);
  assert.equal(/[\u0600-\u06FF]/.test(rEs.question.prompt), false);
  assert.equal(/[\u0600-\u06FF]/.test(rFr.question.prompt), false);
  assert.notEqual(rEs.question.prompt, rFr.question.prompt);
  game.clearAllTimers();
});

test('ai_computing_and_psychology_8_sections_have_balanced_banks_and_start_matches', async () => {
  const fs = await import('node:fs');
  const path = await import('node:path');
  const { CATEGORY_BANKS, CATEGORY_IDS, getQuestionBank, loadQuestionBank } = await import(
    '../../../src/imported_games/clash-of-geniuses/categories_registry.js'
  );

  // 1. Validate ai_computing (2000 applied questions, 500 per tier, 4 langs)
  assert.ok(CATEGORY_IDS.includes('ai_computing'));
  const aiBank = getQuestionBank('ai_computing');
  assert.equal(aiBank.length, 2000);
  for (const item of aiBank) {
    assert.ok(typeof item.id === 'string' && item.id.startsWith('ai_'));
    assert.ok(Number.isInteger(item.a) && item.a >= 0 && item.a <= 2);
    for (const lang of ['ar', 'en', 'fr', 'es']) {
      const entry = item.t?.[lang];
      assert.ok(Array.isArray(entry) && entry.length === 2, `missing ${lang} on ${item.id}`);
      assert.ok(typeof entry[0] === 'string' && entry[0].trim().length > 0);
      assert.ok(Array.isArray(entry[1]) && entry[1].length === 3);
      assert.equal(new Set(entry[1]).size, 3, `dup opts in ${item.id} (${lang})`);
    }
  }
  for (const fname of ['arabic.json', 'english.json', 'french.json', 'spanish.json']) {
    const srcPath = path.resolve(process.cwd(), '..', 'questions', 'ai_computing', fname);
    if (fs.existsSync(srcPath)) {
      const parsed = JSON.parse(fs.readFileSync(srcPath, 'utf8'));
      const byDiff = { easy: 0, medium: 0, hard: 0, expert: 0 };
      for (const q of parsed) byDiff[q.difficulty] = (byDiff[q.difficulty] || 0) + 1;
      assert.deepEqual(byDiff, { easy: 500, medium: 500, hard: 500, expert: 500 }, `ai_computing/${fname} tiers`);
    }
  }

  // Verify fixed factual answer indices & clean options
  const psyBank = getQuestionBank('psychology');
  const psy591 = psyBank.find((q) => q.id === 'psy_0591');
  const psy607 = psyBank.find((q) => q.id === 'psy_0607');
  const psy366 = psyBank.find((q) => q.id === 'psy_0366');
  assert.equal(psy591.t.en[1][psy591.a], 'Regulation');
  assert.equal(psy607.t.en[1][psy607.a], 'Resilience');
  assert.equal(psy366.t.en[1][psy366.a], 'Corrections spread slower than impressions');

  // 2. Validate all 8 psychology sub-sections union cleanly to 2000 unique IDs
  const sectionSpecs = [
    ['psy_behavioral', 252],
    ['psy_personality', 252],
    ['psy_habits', 252],
    ['psy_influence', 252],
    ['psy_dark', 248],
    ['psy_biases', 248],
    ['psy_emotions', 248],
    ['psy_social', 248],
  ];

  const allSectionIds = new Set();
  for (const [secId, expectedCount] of sectionSpecs) {
    assert.ok(CATEGORY_IDS.includes(secId), `missing ${secId} in CATEGORY_IDS`);
    const bank = getQuestionBank(secId);
    assert.equal(bank.length, expectedCount, `${secId} count`);
    for (const item of bank) {
      allSectionIds.add(item.id);
    }
    CATEGORY_BANKS[secId] = null;
    const loaded = await loadQuestionBank(secId, {
      ASSETS: {
        fetch: async (req) => {
          assert.equal(req.url, `https://assets.local/cog_banks/${secId}.json`);
          return new Response(JSON.stringify(bank), { status: 200 });
        },
      },
    });
    assert.equal(loaded.length, expectedCount);
  }
  assert.equal(allSectionIds.size, 2000);

  // 3. Verify live match round starts cleanly for ai_computing
  CATEGORY_BANKS.ai_computing = null;
  const game = await setupGame([
    { id: 'u_1', name: 'سارة', score: 0 },
    { id: 'u_2', name: 'Omar', score: 0 },
  ]);
  game.env = {
    ASSETS: {
      fetch: async () => new Response(JSON.stringify(aiBank), { status: 200 }),
    },
  };
  const s1 = createMockSocket('u_1', true);
  const s2 = createMockSocket('u_2', false);
  game.getSockets = () => [s1, s2];
  await game.webSocketMessage(s2, JSON.stringify({ type: 'join', payload: { languageCode: 'en' } }));
  await game.handleStartGame(s1, 'u_1', true, {
    category: 'ai_computing',
    targetLanguage: 'ar',
    questionCount: 10,
    roundDurationSeconds: 15,
  });
  assert.equal(game.state.category, 'ai_computing');
  const r1 = s1.sent.findLast((m) => m.type === 'new_round');
  assert.ok(r1?.question?.id?.startsWith('ai_'));
  game.clearAllTimers();
});
