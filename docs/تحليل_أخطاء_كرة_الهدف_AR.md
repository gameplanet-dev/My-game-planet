# تحليل كامل للعبة «كرة الهدف» — بحثاً عن الأخطاء التي تُفسد تجربة اللعب

**التاريخ:** 13 سبتمبر 2026
**النطاق:** مسار كرة الهدف كاملاً — واجهة الغرفة، طبقة الإيماءات، عميل الاتصال الحي، محرك الصوت، وخادم المباراة (Durable Object).

---

## 0. الملفات المشمولة في التحليل

| الطبقة | الملف | الحجم |
|---|---|---|
| نموذج الحالة | `lib/src/shared/models/goalball_match.dart` | 275 سطر |
| عميل الاتصال الحي | `lib/src/features/games/data/goalball_live_client.dart` | 353 سطر |
| مخزن Firestore الاحتياطي | `lib/src/features/games/data/goalball_repository.dart` | 232 سطر |
| طبقة الإيماءات | `lib/src/features/games/presentation/goalball_gesture_layer.dart` | 158 سطر |
| منطق اللعب في الواجهة | `lib/src/features/rooms/presentation/room_detail/room_detail_goalball.dart` | 914 سطر |
| ربط الغرفة | `lib/src/features/rooms/presentation/room_detail_screen.dart` | 483 سطر |
| محرك الأصوات | `lib/src/core/audio/audio_feedback_service.dart` | 657 سطر |
| خادم المباراة (سلطة الحسم) | `agora_token_worker/src/goalball_match.js` | 1091 سطر |
| إيقاع الكرة والصوت | `agora_token_worker/src/goalball_tempo.js` | 39 سطر |
| ذكاء البوتات | `agora_token_worker/src/game_bots.js` | 175 سطر |
| بوابة WebSocket | `agora_token_worker/src/index.js` (`connectGoalball`) | — |

> **ملاحظة منهجية:** اللعبة صوتية أولاً (blind-first). لذلك أي «تغذية راجعة» تمر عبر `Accessibility.announce` (أي قارئ الشاشة) تُعدّ **صامتة فعلياً أثناء اللعب**، لأن شاشة التعليمات نفسها تطلب من اللاعب إيقاف TalkBack / VoiceOver لأجل زمن الاستجابة. هذا المبدأ هو أساس ترتيب الخطورة في هذا التقرير.

---

## 1. أخطاء عالية الخطورة — تُفسد اللعب فعلاً

### 🔴 1.1 فشل الاتصال الأولي: لا إعادة محاولة، ولا أي إشعار للاعب

**الملفات:** `goalball_live_client.dart:106-117` و `room_detail_goalball.dart:16-25`

```dart
} on GoalballLiveException {
  _channel = null;
  rethrow;                    // ← لا يوجد _scheduleReconnect() هنا
} catch (_) {
  _channel = null;
  throw const GoalballLiveException('تعذر الاتصال بخادم كرة الهدف...');
}
```

`_openConnection` تُعيد الرمي دون جدولة إعادة اتصال، و`connect()` لا تجدول شيئاً. ثم في الواجهة:

```dart
} on GoalballLiveException {
  // تظل واجهة الغرفة والدردشة متاحة إذا لم ينشر المالك خادم اللعبة بعد.
}
```

الاستثناء **يُبتلع بالكامل**، و`_goalballConnectionRoomId` تُضبط مسبقاً على `room.id`، فلا تُعاد المحاولة أبداً.

**الأثر على اللاعب:** يدخل الغرفة، الدردشة والصوت يعملان، الشاشة تبدو طبيعية تماماً… لكن اللعبة ميتة. لا صوت، لا رسالة، لا إعادة محاولة. إذا ضغط «بدء اللعبة» فلن يسمع شيئاً (لأن رسالة الخطأ تُرسل عبر قارئ الشاشة المُطفأ). اللاعب لا يملك أي مؤشر أنه معطّل — عليه أن يخرج من الغرفة ويدخل من جديد.

**الإصلاح:** جدولة إعادة الاتصال داخل `_openConnection` نفسها عند الفشل الأولي، وإظهار/نطق خطأ حقيقي (انظر 1.4).

---

### 🔴 1.2 صوت الرمية يُشغَّل قبل إرسالها — فإذا فشل الإرسال بقي الصوت بلا رمية

**الملف:** `room_detail_goalball.dart:379-394`

```dart
if (gesture == 'up') {
  _activeGoalballThrowKey = preparationKey;
  _claimGoalballAudioEvent('thrown:${liveMatch.round}:$userId:up');
  _playLocalGoalballThrow(liveMatch, AppSound.goalballThrowUp);   // ← الصوت أولاً
  client.throwBall(GoalballDirection.up);                          // ← ثم الإرسال (قد يرمي استثناءً)
}
```

و`throwBall` ← `_send` يرمي `GoalballLiveException` في حالتين (`goalball_live_client.dart:272-288`): القناة `null`، أو فشل الكتابة في المقبس. و`_handleGoalballGesture` لا يوجد فيها أي `try/catch` — والاستدعاء قادم مباشرة من معالج حدث المؤشر في `GoalballGestureLayer`.

**الأثر:**
1. اللاعب **يسمع** صوت رمية كامل.
2. الخادم **لم يستقبل** أي رمية.
3. الجولة تتجمّد: لا صد، لا هدف، لا انتهاء.
4. استثناء غير ملتقط يُسجَّل في `FlutterError` عند كل محاولة.
5. `_activeGoalballThrowKey` يبقى مضبوطاً، فيُمنع اللاعب من إعادة الرمي (`if (_activeGoalballThrowKey == preparationKey) return;`).

اللاعب يبقى ينتظر ردّ فعل لا يأتي أبداً. هذا أسوأ نمط ممكن في لعبة صوتية: **تغذية راجعة كاذبة**.

**الإصلاح:** إرسال أولاً (`await`/`try`) ثم تشغيل الصوت عند النجاح فقط، مع تمرير فشل الإرسال إلى رسالة مسموعة وإعادة تعيين `_activeGoalballThrowKey`.

---

### 🔴 1.3 إسقاط الرمية بصمت خلال مؤثر الهدف

**الملف:** `room_detail_goalball.dart:361-375`

```dart
if (now < _goalballEffectThrowReadyAt) {
  final remaining = _goalballEffectThrowReadyAt - now;
  if (remaining > 0 && remaining <= 385) {
    Timer(Duration(milliseconds: remaining), () { /* تأجيل الرمية */ });
  }
  return;      // ← ما زاد عن 385ms يُسقَط بلا أي إشعار
}
```

الرقم 385 مضبوط على `_goalballBlockSoundMs = 384` (الصد)، لكن مؤثر **الهدف** مدته `_goalballGoalSoundMs = 888` (`room_detail_goalball.dart:5-6`). أي رمية تُطلب في أول ~500ms من صوت الهدف تُهمَل تماماً: لا صوت، لا إعلان، لا خطأ.

**الأثر:** بعد كل هدف، هناك نافذة ~نصف ثانية يكون فيها اللاعب — وهو يسمع صوت الهدف ويهيّئ نفسه للجولة التالية — قد رمى بالفعل ذهنياً، فلا يحدث شيء. وبما أن الضغط النفسي مرتفع (ساعة رمية 22 ثانية، انظر 2.3)، هذا يعني فقدان رميات متكررة.

**الإصلاح:** تعميم التأجيل ليغطي أطول المؤثرات (888ms) بدل 385، أو إسقاط الرمية مع **إشعار صوتي** واضح.

---

### 🔴 1.4 كل الرسائل النصية تعتمد على قارئ الشاشة… الذي تطلب التعليمات إيقافه

**الملف:** `lib/src/core/accessibility/accessibility.dart:8-17`

```dart
static void announce(BuildContext context, String message) {
  SemanticsService.sendAnnouncement(view, message, direction);   // قناة قارئ الشاشة فقط
}
```

ولا يوجد أي بديل: لا `flutter_tts` ولا مشغّل رسائل صوتية في `pubspec.yaml` (تم التحقق: لا حزمة TTS إطلاقاً).

وفي المقابل، شاشة التعليمات `goalball_how_to_play_screen.dart:53-55` تقول حرفياً:

> «لأسرع استجابة، أوقف TalkBack أو VoiceOver بنفسك قبل اللعب.»

**النتيجة المنطقية:** أثناء اللعب الحقيقي، كل هذه الرسائل صامتة تماماً:

| الحدث | المصدر | ما يسمعه اللاعب فعلياً |
|---|---|---|
| صد في اتجاه غير صحيح | `missed_defense` — سطر 256-264 | اهتزاز قصير فقط |
| تعذر الاتصال بخادم اللعبة | `connectionError` — سطر 265-272 | **لا شيء** |
| أخطاء الخادم (استبدال، بوت، …) | `error` — سطر 273-283 | **لا شيء** |
| بدء / إيقاف / إيقاف مؤقت / استئناف | أسطر 34-70 | صوت مؤثر عام فقط |
| استبدال لاعب / إضافة بوت / حظر بوت | أسطر 188-255 | **لا شيء** |
| مبروك الفوز / حظ موفق / تعادل | أسطر 126-187 | صوت فوز أو خسارة |

القناة الوحيدة الموثوقة أثناء اللعب هي **ستة ملفات صوتية** في `assets/audio/games/goalball/`.

**الإصلاح:** قناة إعلان مستقلة عن قارئ الشاشة (TTS محلي أو مقاطع صوتية مُسجَّلة مسبقاً لكل رسالة حرجة)، على الأقل للأخطاء وفقد الاتصال.

---

### 🔴 1.5 النتيجة لا تُعلَن أبداً في النمط العادي (خمسة أهداف)

**الملف:** `room_detail_goalball.dart:894-903`

```dart
return Semantics(
  label: score,
  liveRegion: match.isFreeGoals,     // ← في نمط الخمسة أهداف = false
  child: ExcludeSemantics(child: ...),
);
```

في النمط العادي `liveRegion == false`، فلا يُعلَن تغيّر النتيجة عند تسجيل هدف. ومعالج الحدث `case 'goal'` (سطر 112-125) يشغّل صوت الهدف فقط — **دون أي نطق للنتيجة**. أي أن اللاعب يسمع «حدث هدف» لكنه لا يعرف النتيجة التراكمية.

والأسوأ: تعليمات اللعبة `goalball_how_to_play_screen.dart:64-67` تدّعي:

> «يمكن لكل الموجودين فتح إجراءات الغرفة وقراءة النتيجة في أي وقت.»

لكن ورقة إجراءات كرة الهدف `_showGoalballActions` (`room_detail_goalball.dart:595-799`) **لا تحتوي أي عنصر يعرض النتيجة** — العناصر هي: من في الغرفة، إيقاف اللعبة، إيقاف مؤقت، بدء اللعبة، كيفية اللعب، إضافة بوت، خصوصية الغرفة، دعوة أصدقاء، مغادرة. لا شيء عن النتيجة.

**الأثر:** يمكن أن تنتهي مباراة كاملة دون أن يعرف اللاعب أبداً أنها كانت 3-2 أو 5-0. التعليق النصي الوحيد الموجود هو أعلى الشاشة، وهو غير مُعلَن في هذا النمط.

---

## 2. أخطاء متوسطة الخطورة

### 🟠 2.1 عتبة الإيماءة 8 بكسل — الرمية تُلتزم قبل أن يقصدها اللاعب

**الملف:** `goalball_gesture_layer.dart:29-32`

```dart
static const _prepThreshold = 20.0;
static const _instantThreshold = 8.0;        // ← 8 بكسل فقط!
static const _minimumFlickDistance = 4.0;
```

بعد أن يُتمّ اللاعب التحضير، **أي لمسة جديدة تتحرك 8 بكسل منطقية تلتزم فوراً كرمية أو صد**. لا نافذة تأكيد، ولا طريقة للتراجع. ولمسة الإصبع العادية على الشاشة تتحرك عادة بين 4 و10 بكسل — أي أن العتبة تقع داخل مدى ضجيج اللمس الطبيعي.

والأخطر: طبقة الإيماءات تغلّف لوحة تحكم الغرفة كاملة:

```dart
// room_detail_screen.dart:462-471
if (room.type == RoomTableType.goalball) {
  return GoalballGestureLayer(
    active: goalballMatch?.isRunning == true && goalballMatch!.isPlayer(userId),
    onGesture: ..., onHorizontalTouch: ..., child: controls,
  );
}
```

و`controls` تحتوي زر الميكروفون:

```dart
// room_detail_controls.dart:136
onTap: onMicrophoneTap,
```

**الأثر:** لاعب نشط يضغط زر الميكروفون (أو أي عنصر داخل اللوحة) بحركة إصبع طبيعية = رمية أو صد غير مقصود. الزر يعمل **و** الإيماءة تُرسل في الوقت نفسه، لأن `Listener` يعمل بـ `HitTestBehavior.translucent` ولا يستهلك الحدث.

**الإصلاح:** رفع `_instantThreshold` إلى ما يعادل ~24-32 بكسل مع استخدام السرعة (velocity) لا المسافة وحدها، أو استثناء مناطق الأزرار من الطبقة.

---

### 🟠 2.2 تصنيف الاتجاه متحيّز نحو «الأسفل» — الصد الخاطئ يُسجَّل هدفاً

**الملف:** `goalball_gesture_layer.dart:140-157`

```dart
if (dy > 0 && absY >= absX * 0.70) return 'down';   // ← يُقيَّم أولاً، بعتبة متسامحة (≈35°)
if (dy < 0 && absY >= absX * 0.85) return 'up';     // ← عتبة أصرم (≈40°)
return dx >= 0 ? 'right' : 'left';
```

عتبتان غير متماثلتين، وفرع «الأسفل» يُقيَّم أولاً. أي أن سحبة أفقية (لرمي الوسط) ينحرف مسارها الإبهامي أكثر من ~35° للأسفل تُصنَّف «down»:

- للمهاجم: رمية في اتجاه خاطئ.
- للمدافع: `expectedDefenseGesture()` في الخادم (`goalball_match.js:861-866`) يعيد `'left'`/`'right'` للرمية الوسطى، فيرد الخادم `missed_defense` (`goalball_match.js:571-574`) → **الهدف يُحتسب للخصم** بسبب انحراف 5 درجات في زاوية السحب.

**الإصلاح:** توحيد العتبتين، وحساب الاتجاه بنسبة الإسقاط على محاور مع هامش تعليق (hysteresis)، وعدم منح «down» أولوية مطلقة.

---

### 🟠 2.3 الرمية التلقائية بعد 22 ثانية: لا عدّاد، ولا إعلان

**الملف:** `goalball_match.js:927-942`

```dart
const delay = remainingThrowWait + 22000;
this.shotClockTimer = setTimeout(() => {
  if (this.state?.status === 'running' && this.state.ballHolderId === playerId && this.state.direction === null) {
    const directions = ['center', 'up', 'down'];
    const randomDir = directions[Math.floor(Math.random() * directions.length)];
    this.throwFor(playerId, randomDir)...
  }
}, delay);
```

الخادم يرمي تلقائياً باتجاه عشوائي بعد 22 ثانية. العميل لا يعرض ولا ينطق أي عدّاد تنازلي، ولا يوجد حدث `shotClockWarning`.

**الأثر:** اللاعب يسمع فجأة صوت رمية لم يقم بها، والكرة انتقلت — بلا أي تفسير مسموع. هذا مربك بشكل خاص للاعب الجديد.

**الإصلاح:** تحذير صوتي عند 10 و5 و2 ثانية (نغمة قصيرة مميزة)، أو رسالة مسموعة عند انتهاء المهلة.

---

### 🟠 2.4 اللاعب المنقطع: الكرة لا تبقى محفوظة — بل تُرمى باسمه

**الملف:** `goalball_match.js:117-129`

```dart
webSocketClose(socket) {
  const identity = socket.deserializeAttachment() || {};
  const uid = identity?.uid || '';
  if (uid && !this.isBot(uid) && this.state) {
    this.state.disconnectedAt ||= {};
    this.state.disconnectedAt[uid] = Date.now();
    this.ctx.storage.put('match', this.state).catch(() => {});
  }
  ...
  // ← لا يوجد this.cancelShotClock()
}
```

`webSocketClose` **لا تُلغي ساعة الرمية**. فإذا كان حامل الكرة منقطعاً، فإن مؤقت الـ22 ثانية يُطلق رمية عشوائية باسمه.

وتعليمات اللعبة `goalball_how_to_play_screen.dart:64-67` تقول صراحة:

> «وإذا كانت الكرة مع المنقطع، تبقى محفوظة باسمه حتى يعود ويكمل من المكان نفسه.»

**تعارض مباشر بين الوثيقة والسلوك الفعلي.** بالإضافة إلى أن الخصم يبقى أمام رمية عشوائية لا يتحكم بها أحد.

---

### 🟠 2.5 إعادة الاتصال تُصفّر ساعة الرمية

**الملف:** `goalball_match.js:769-809`

```dart
async resumeMatchAfterConnection() {
  ...
  if (this.isBot(this.state.ballHolderId)) {
    this.scheduleBotTurn();
  } else {
    this.scheduleShotClock(this.state.ballHolderId);   // ← إعادة تشغيل 22 ثانية من الصفر
  }
}
```

وتُستدعى من `fetch()` عند **كل** اتصال جديد (سطر 101-103). و`scheduleShotClock` تلغي المؤقت القديم وتبدأ من جديد (`goalball_match.js:927-931`).

**الأثر:** أي انقطاع عابر (أو تعمّد) يمنح اللاعب 22 ثانية جديدة. تكرار قطع/وصل الشبكة = تأخير لا نهائي للرمية. كما أن `resumeMatchAfterConnection` تُصفّر مؤقت الهدف الجاري إن لم ينته موعده، وهذا مقصود.

*(ملاحظة: `scheduleMatchEnd` لا تتأثر، لأنها تحسب التأخير من `endsAt` المطلق — لا خلل هنا.)*

---

### 🟠 2.6 تأجيل صوت الرمية يقتطع من نافذة الصد الفعلية

**الملف:** `audio_feedback_service.dart:167-199`

```dart
final elapsedSincePrepare = now - _lastGoalballPrepareAt;
if (elapsedSincePrepare >= 0 && elapsedSincePrepare < 80) {
  await Future<void>.delayed(Duration(milliseconds: 80 - elapsedSincePrepare));   // ← تأخير حتى 80ms
}
...
_goalballThrowExpectedEndAt = DateTime.now().millisecondsSinceEpoch + intervalMs.round();
```

النافذة الدفاعية على الخادم هي آخر 30% من زمن الملف (`goalball_tempo.js:5-6، 34-39`) — أي 300ms عند أسرع إيقاع (1000ms) و450ms عند 1500ms. تأخير 80ms في تشغيل الصوت لدى المدافع يعني فقدان ما يصل إلى **~27% من نافذته**.

ويضاف إلى ذلك أن `_playLocalGoalballThrow` (`room_detail_goalball.dart:432-443`) يقرأ `ballSoundIntervalMs` من **اللقطة العامة** لا من حدث `thrown`:

```dart
final liveInterval = ref.read(goalballLiveClientProvider).current?.ballSoundIntervalMs;
```

و`publicState()` (`goalball_match.js:897`) يحسبها هكذا:

```js
ballSoundIntervalMs: ballSoundIntervalFor(this.state.noGoalRounds || 0),   // بلا تمرير direction
```

بينما حدث `thrown` يحمل القيمة الدقيقة للاتجاه (`goalball_match.js:520-523`). وعند مرحلة 1500ms فإن رمية `up` مدتها الحقيقية **1476.984ms** لا 1500 (موثّق في `goalball_tempo.js:9-15`). فاللاعب نفسه يسمع رميته بمدة مختلفة عن الخصم — فرق 23ms، صغير لكنه مؤشر على عدم اتساق مصدر البيانات.

---

### 🟠 2.7 نافذة الصد الموعودة 250ms غير قابلة للوصول

**الملف:** `goalball_match.js:549-568`

```js
const networkLeadMs = 40;
const serverTimeoutMs = Math.max(150, this.state.ballSoundIntervalMs - networkLeadMs);
this.goalTimer = setTimeout(() => { this.resolveThrowAtDeadline(attackerId); }, serverTimeoutMs);
...
const latestDefendAt = this.state.throwDeadline ? this.state.throwDeadline + 250 : Number.MAX_SAFE_INTEGER;
if (now < earliestDefendAt || now > latestDefendAt) return;
```

مؤقت الحسم يشتعل عند `thrownAt + interval - 40`، أي **قبل** `throwDeadline` بـ40ms. وبعد الحسم تُصفَّر `direction` (`resolveBlock` سطر 600، `scoreGoal` سطر 637)، فتصبح `defend()` تخرج مبكراً عند `if (this.state.direction === null) return;`.

**النتيجة:** سماح الـ250ms بعد المهلة **ميت تماماً**، والنافذة الفعلية أقصر بـ40ms من المعلن. عند أسرع إيقاع: النافذة الحقيقية 260ms بدل 300ms، وإذا أضفنا تأخير الصوت من 2.6 تصبح الفعالية ~180ms — أقل من ثلث ما تظنه اللعبة.

---

## 3. ملاحظات منخفضة الخطورة ونظافة كود

| # | الموضع | الوصف |
|---|---|---|
| 3.1 | `room_detail_goalball.dart:402-404` | **كود ميت:** `if (match.direction != null) client.defend(gesture);` غير قابل للوصول — الفرع في السطر 349 يُعيد دائماً. |
| 3.2 | `goalball_match.js:282` | `Boolean(botParticipant && playerTwo.isBot)` دائماً `false`، لأن `sanitizePlayer`/`botAsPlayer` تُعيد `{id, name}` بلا `isBot`. يعمل حالياً بالمصادفة لأن البوت لا يدخل `lobbyPlayerOrder` أبداً. هشّ. |
| 3.3 | `goalball_match.js:725-740، 1049-1053` | كود ميت: `scheduleHumanBotHandoff`, `handoffHumanToBot`, `isUserConnected`. |
| 3.4 | `goalball_match.js:427-441` | `stop()` لا تُصفّر `attackerId`/`defenderId`/`pendingDefenderId` بينما `pause()` و`finishTimedMatch()` تفعلان. |
| 3.5 | `room_detail_goalball.dart:257` | `missed_defense` تُشغّل `HapticFeedback.vibrate()` بينما `goalball_gesture_layer.dart:5-6` ينص صراحةً على تجنّب الاهتزاز حمايةً لإدراك الصوت. تعارض مبدئي. |
| 3.6 | `room_detail_goalball.dart:842-855` | مؤقّت `Timer.periodic(1s)` مع `setState` يعمل بلا توقف طوال بقاء الغرفة مفتوحة حتى لو لا توجد مباراة. استهلاك وإعادة بناء لا داعي لهما. |
| 3.7 | `room_detail_screen.dart:371-373` | `checkTimedFinish()` داخل مهلة زمنية بلا `try/catch`؛ و`_sendControl` ← `_send` قد ترمي `GoalballLiveException` إذا فشلت الكتابة في المقبس → استثناء غير ملتقط كل ثانية في نافذة انتهاء المباراة. |
| 3.8 | `goalball_live_client.dart:6` | `IOWebSocketChannel` من `dart:io` — لا يعمل على Flutter Web، خلافاً للتعليق في السطر 75 الذي يذكر توافق الويب. (غير خاص بكرة الهدف: نفس النمط في 99 و حجر-ورق-مقص.) |
| 3.9 | `goalball_match.js:488-494` | `prepare()` تكتفي بالبث ولا تخزّن حالة تحضير، والخادم **لا يتحقق** من التحضير عند الرمي (`throwFor` سطر 502-555). فشرط «التحضير إلزامي» موجود في العميل فقط — لا توجد شبكة أمان من جهة الخادم إن اختلّت الحالة المحلية. |
| 3.10 | `room_detail_goalball.dart:416-423` | `_goalballEffectPrepareReadyAt` هو قفل **محلي** فقط، وقيمة `_preparedGoalballRoundKey` مربوطة برقم الجولة من الخادم؛ أي حدث حسم مفقود أثناء انقطاع لحظي يُبقي الحالة المحلية غير متسقة (تتعافى فقط لأن أرقام الجولات تتصاعد). |

---

## 4. ما تم التحقق منه ووجدته سليماً

من الأمانة الإشارة إلى أن معظم الطبقات الصلبة مكتوبة بجودة عالية:

- **السلطة على الخادم:** الجهات (playerOne/playerTwo) مثبّتة في حالة Durable Object ولا تتبدّل عند انقطاع الاتصال (`goalball_match.js:96-98، 766-768`)، والحسم يتم بمؤقت الخادم لا بادعاء العميل.
- **الحماية:** تحقق HMAC لقائمة الأعضاء (`verifyMembersHmac`)، تحقق عضوية الغرفة و Firebase token في البوابة (`index.js:1232-1238`)، وكل أمر حسّاس يتحقق من `identity.isOwner` أو `isCurrentHolder`.
- **إيقاع الكرة:** منطق `ballSoundIntervalFor` / `defenseOpensAtFor` متسق مع اختبارات `goalball_tempo.test.js` (كل الحالات تمر منطقياً: 1500→1300→1200→1000، والعتبة 30%).
- **التعافي الزمني:** `finishTimedMatch` تؤجّل الإغلاق حتى تُحسم الرمية الجارية (`goalball_match.js:990-999`) — منطق صحيح.
- **البوتات:** احتمالات الصد والزمن المتفاعل (`game_bots.js:77-97`) مضبوطة داخل نافذة الدفاع الفعلية ولا تتجاوزها.
- **التوطين:** كل نصوص كرة الهدف (24 مفتاحاً) موجودة في `english.dart` / `french.dart` / `spanish.dart`، و`errorText` تعرض رسالة عامة مترجمة بدل نص عربي خام للمستخدم غير العربي.
- **اختبار الإيماءات:** `test/goalball_gesture_layer_test.dart` يغطي 6 سيناريوهات حقيقية (فصل التحضير عن الرمي، السحب الأفقي، الميل للأسفل) وكلها سليمة منطقياً.

---

## 5. خطة إصلاح مرتّبة حسب الأثر

### المرحلة الأولى — إصلاحات فورية (تُصلح «اللعب المكسور»)
1. **إعادة اتصال تلقائية عند الفشل الأولي** + رسالة مسموعة عند الفشل. *(1.1)*
2. **عكس ترتيب الرمية:** إرسال → ثم صوت. مع `try/catch` وإعادة تعيين `_activeGoalballThrowKey`. *(1.2)*
3. **توسيع نافذة تأجيل الرمية** لتغطية صوت الهدف (888ms)، أو إشعار مسموع عند الإسقاط. *(1.3)*
4. **قناة إعلان مستقلة عن قارئ الشاشة** للأخطاء وفقد الاتصال وفقدان الصد. *(1.4)*

### المرحلة الثانية — تجربة اللعب
5. **نطق النتيجة بعد كل هدف** في النمط العادي، وإضافة النتيجة إلى ورقة الإجراءات. *(1.5)*
6. **تحذير صوتي لساعة الرمية** قبل الانتهاء. *(2.3)*
7. **رفع عتبة الإيماءة** إلى 24-32 بكسل مع اعتماد السرعة، واستثناء مناطق الأزرار. *(2.1)*
8. **توحيد عتبات تصنيف الاتجاه** وإزالة أولوية «down» المطلقة. *(2.2)*

### المرحلة الثالثة — الاتساق والوثائق
9. **إلغاء ساعة الرمية عند انقطاع الحامل** ليطابق السلوك نص التعليمات، أو تحديث نص التعليمات. *(2.4)*
10. **عدم تصفير ساعة الرمية عند إعادة الاتصال.** *(2.5)*
11. **توحيد مصدر `ballSoundIntervalMs`** ليكون قيمة حدث `thrown` دائماً (مع تمرير `direction` في `publicState`). *(2.6)*
12. **إزالة/تصحيح نافذة الـ250ms** وتقصير `networkLeadMs` أو توثيق النافذة الفعلية. *(2.7)*
13. **تنظيف الكود الميت** وإضافة `try/catch` حول `checkTimedFinish`. *(3.1-3.7)*

---

## 6. خلاصة تنفيذية

البنية التحتية لكرة الهدف **قوية**: سلطة الخادم واضحة، الجهات مثبّتة، الحماية محكمة، ومنطق الإيقاع مدروس بعناية. المشكلة ليست في المحرّك، بل في **طبقة التغذية الراجعة أثناء اللعب**:

> اللعبة صُمّمت لتعمل بلا قارئ شاشة (وهذا صحيح لأجل زمن الاستجابة)، لكن معظم رسائلها — بما فيها الأخطاء وفقد الاتصال وفقدان الصد والنتيجة — تُرسَل **عبر قارئ الشاشة فقط**. النتيجة أن اللاعب أثناء اللعب الفعلي يسمع المؤثرات الصوتية الستة، ولا شيء غيرها.

ولهذا فإن أخطر خمسة أخطاء في هذا التقرير (1.1 → 1.5) تشترك في نمط واحد: **اللاعب لا يعرف ما حدث**. ثم يأتي في المرتبة الثانية مجموعة أخطاء الدقة (2.1، 2.2، 2.7) التي تجعل الرميات والصدود تُلتزم أو تُصنَّف بشكل غير دقيق رغم أن نوايا اللاعب صحيحة.

**أعلى أولوية عملية:** إصلاح 1.2 (الرمية الكاذبة) و1.4 (قناة الإعلان) — الأول لأنه يكسر الجولة فعلياً، والثاني لأنه يضاعف أثر كل خطأ آخر في اللعبة.
