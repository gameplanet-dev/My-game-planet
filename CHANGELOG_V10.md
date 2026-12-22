# GamePlanet v10 - changes from v9 (Goalball gestures only)

Scope: only wrong-direction throws and wrong defends. Timing, window length and ball speed are unchanged.

1. Throw commit 18 px -> 12 px measured from the prepare apex (`goalballThrowCommit`). Physical px, same in portrait and landscape. Up/down/center no longer need a long drag.
2. Prepare is offered after a 6 px horizontal-dominant settle (`goalballPrepareSettle`) and can be re-offered in the same touch (side change or after 60 ms).
3. Throw direction comes from net movement after the prepare apex (`goalballThrowAfterPrepare`, axis ratio 1.25). A free horizontal throw in a new touch needs ratio 3.0. Continuing in the prepare direction is never a throw; center is the reversal only.
4. A wrong-direction send no longer latches the touch (retry in the same touch).
5. Defend commit stays 18 px. If the live expectation matches, it is sent at once. The client expectation window opens 200 ms early (`goalballExpectationLeadMs`); the server window is unchanged.
6. Server: the defender sends `thrownAck`; the window shifts by the measured round trip, capped at 150 ms, ignored under 20 ms (`goalballLatencyGraceMaxMs`, set 0 to disable). Window length is not changed.
7. Server tolerance of 100 ms between prepare and throw (`goalballPrepareThrowToleranceMs`).
8. Early or late defend gets `defend_rejected` (reason early|late). Early defend is still rejected. Heavy haptic on rejection, light haptic on a throw without prepare.
- Tests: `test/goalball_gesture_machine_test.dart` (new), `test/goalball_gesture_layer_test.dart`, `agora_token_worker/test/goalball_defense_test.mjs`.
- Not tested on a real device or with TalkBack.
