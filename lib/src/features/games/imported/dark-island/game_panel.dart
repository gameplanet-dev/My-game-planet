import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gameplanet/src/core/accessibility/game_announcer.dart';
import 'package:gameplanet/src/core/audio/audio_feedback_service.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/core/theme/gameplanet_semantics.dart';
import 'package:gameplanet/src/features/settings/application/settings_controller.dart';
import 'package:gameplanet/src/shared/models/room.dart';

import 'dark_island_voice_pack.dart';
import 'game_live_client.dart';
import 'panel_rules.dart';

part 'game_panel_audio.dart';
part 'game_panel_widgets.dart';
part 'game_panel_hud.dart';

/// هل تُعرض لوحة جزيرة الظلام الآن؟
///
/// **قرار بحت ليُحرس باختبار لا بالعين.** والحالات الأربع كلها تُحسم هنا في
/// موضع واحد، فلا يُعاد اشتقاقها داخل `build`:
///
/// - `waiting` (قبل البدء) ⇒ لا لوحة. الغرفة وحدها.
/// - `in_progress` ⇒ اللوحة.
/// - `paused` (موقوفة مؤقتاً) ⇒ لا لوحة.
/// - `finished` (انتهت) ⇒ لا لوحة.
///
/// **والحالة هي مصدر الحقيقة لا الحقول.** لماذا لا نفحص `started` و`winnerId`
/// هنا مباشرة؟ لأن `gameStatus` في `GameLiveClient` هو الاشتقاق الوحيد
/// الموثَّق لهما، ولو فُحصا ثانيةً لصار لدينا مصدران لحقيقة واحدة — وهو أصل
/// عطل «بدء المباراة الثانية» نفسه (مسند الواجهة خالف مسند الخادم). وبهذا
/// تُغطّى `paused` **بنيوياً** وإن لم تكن قابلة للوصول اليوم.
///
/// **ولا تظنّ هذا تناقضاً مع `ImportedGameIntegration.isMatchActive`:** تلك
/// تُعدّ `paused` **مباراةً قائمة** لأن غرضها إبقاء مؤثرات خلفية الغرفة
/// موقوفة (وهو سلوك كرة الهدف)، وهذا الغرض آخر: إظهار لوحة اللعب. فمباراة
/// موقوفة مؤقتاً = مؤثرات الغرفة تبقى موقوفة **و** لوحة اللعبة تختفي. فلا
/// يُوحَّد الشرطان، ولا يُغيَّر أحدهما ليطابق الآخر.
bool shouldShowDarkIslandPanel({
  required bool isSpectator,
  required String gameStatus,
}) => !isSpectator && gameStatus == 'in_progress';

/// صوت تغيّر الاتصال — **دالة حرّة لا شرطاً داخل الواجهة**، لتُقاس باختبار
/// بلا تشغيل صوت.
///
/// والشرط الوحيد الذي نُصّ عليه في د٧ أن الصوتين **مختلفان**: صوت واحد
/// للحالتين يجعل اللاعب — وهو لا يرى شيئاً — لا يعرف هل انقطع الاتصال أم عاد،
/// فيظنّ نفسه متصلاً ويحرّك بلا أثر. فبصوت واحد يسوء الأمر عن الصمت.
///
/// **والأصوات المحايدة عمداً:** لو استُعير صوت ذو معنى داخل اللعبة (انتقال
/// منطقة · إمداد · هجوم) لَقرأه اللاعب حدثاً في العالم لا في الاتصال.
String darkIslandConnectionAsset({required bool connected}) =>
    connected ? 'island_ui_click.wav' : 'island_warning_alarm.wav';

class GamePanel extends ConsumerStatefulWidget {
  const GamePanel({
    required this.room,
    required this.currentUserId,
    this.enableConnection = true,
    super.key,
  });

  final Room room;
  final String currentUserId;
  final bool enableConnection;

  @override
  ConsumerState<GamePanel> createState() => _GamePanelState();
}

class _GamePanelState extends ConsumerState<GamePanel> {
  late GameLiveClient _client;
  StreamSubscription<DarkIslandSnapshot>? _snapshotSubscription;
  StreamSubscription<DarkIslandEvent>? _eventSubscription;
  StreamSubscription<DarkIslandError>? _errorSubscription;
  StreamSubscription<bool>? _connectionSubscription;
  late final DarkIslandAudioController _audioController;
  DarkIslandSnapshot _snapshot = const DarkIslandSnapshot();
  String _mode = 'defense';

  /// **وضع التحكم: إيماءات (الافتراضي) أو أزرار.**
  ///
  /// **ولماذا كان لازماً أصلاً؟** لأن سطح الإيماءات يعتمد على `Listener` يقرأ
  /// إزاحة الإصبع الخام، وهذا **لا يعمل مع قارئ الشاشة**: تتبّع TalkBack يستهلك
  /// السحب باتجاه واحد فلا يصل إلى اللعبة، وسحبُ الإصبعين للتمرير يُقرأ تمريراً
  /// لا أمراً. واللاعب الكفيف يبقى بسطحٍ لا يستجيب — وهو أسوأ من غياب التحكم:
  /// يظنّ أن اللعبة عطلت.
  ///
  /// **والافتراضي إيماءات** لأنها أسرع لمن تعوّدها (عتبتان مقیستان في
  /// `panel_rules.dart`)، والتبديل قرار اللاعب لا قرارنا.
  ///
  /// **والأزرار لا تحمل قاعدة جديدة:** كل زرّ ينادي `_handleGesture` بالاتجاه
  /// نفسه الذي تُنتجه الإيماءة، والقاعدة (أي بطاقة تُستخدم، ومتى) تبقى في
  /// موضع واحد. فلو نسخنا الشروط في الأزرار لصار للعبة مساران يفترقان عند أول
  /// تعديل — وهو الصنف نفسه الذي أنتج تفاوت شرط الاختفاء بين اللوحة والخادم.
  String? _lastError;
  bool _connecting = false;
  bool _positionAnnouncedByEvent = false;
  String? _lastAnnouncedPosition;
  bool _planeDropBriefed = false;
  bool _attackLaunchedJustAnnounced = false;
  String? _guardianUserId;
  final Set<int> _planeDropCountdownAnnounced = <int>{};
  Timer? _planeDropTicker;
  Timer? _airdropUnlockTimer;
  double _airdropUnlockProgress = 0.0;
  bool _isUnlockingAirdrop = false;
  String? _lastQueriedEffect;
  int? _lastBeaconGap;
  bool _connectionLost = false;
  BuildContext? _resultDialogContext;

  @override
  void initState() {
    super.initState();
    _audioController = DarkIslandAudioController(
      ref.read(audioFeedbackProvider),
    );
    _bindClient();
  }

  @override
  void didUpdateWidget(covariant GamePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.room.id != widget.room.id ||
        oldWidget.currentUserId != widget.currentUserId) {
      _dismissResultDialog();
      _connecting = false;
      _connectionLost = false;
      _bindClient();
    } else if (!oldWidget.enableConnection && widget.enableConnection) {
      _connect();
    } else if (widget.enableConnection && oldWidget.room != widget.room) {
      unawaited(_client.syncRoom(widget.room));
    }
  }

  void _bindClient() {
    _snapshotSubscription?.cancel();
    _eventSubscription?.cancel();
    _errorSubscription?.cancel();
    _connectionSubscription?.cancel();
    _planeDropTicker?.cancel();
    _planeDropTicker = null;

    _client = GameLiveClient.getForRoom(
      widget.room,
      currentUserId: widget.currentUserId,
    );
    _snapshot = _client.latest;
    _guardianUserId = _client.latest.guardianId;
    _mode = 'defense';
    _lastError = null;
    _lastAnnouncedPosition = null;
    _lastBeaconGap = null;
    _attackLaunchedJustAnnounced = false;
    _lastQueriedEffect = null;
    _planeDropBriefed = false;
    _planeDropCountdownAnnounced.clear();
    _cancelAirdropUnlock(silent: true);

    _snapshotSubscription = _client.snapshots.listen((snapshot) {
      if (!mounted) return;
      final previous = _snapshot;
      final restartedMatch = !previous.started && snapshot.started;
      final stoppedMatch = previous.started && !snapshot.started;
      setState(() {
        _snapshot = snapshot;
        if (snapshot.guardianId != null && snapshot.guardianId!.isNotEmpty) {
          _guardianUserId = snapshot.guardianId;
        } else if (stoppedMatch) {
          _guardianUserId = null;
        }
        if (restartedMatch || stoppedMatch) {
          _mode = 'defense';
          _lastError = null;
          _lastAnnouncedPosition = null;
          _lastBeaconGap = null;
          _attackLaunchedJustAnnounced = false;
        }
      });
      if (restartedMatch ||
          stoppedMatch ||
          !_canClaimAirdropNear(snapshot)) {
        _cancelAirdropUnlock(silent: true);
      }
      unawaited(_audioController.onSnapshot(snapshot));
      _briefPlaneDropIfMissed(snapshot);
      _syncPlaneDropCountdown(snapshot);
      _announceSnapshot(snapshot);
    });
    _eventSubscription = _client.events.listen(_handleEvent);
    _errorSubscription = _client.errors.listen((error) {
      if (!mounted) return;
      // **و`connection_error` لا يكتب شيئاً هنا ولا يُعلَن.** صار للفقد مجراه
      // الخاصّ (`connectionChanges`) بصوت الانقطاع، **والكلام للمنصّة (ع١٧)**.
      // ولو أُعلن هنا أيضاً لسمع اللاعب **إعلانين لانقطاع واحد** — «الاتصال غير
      // مستقر» ثم كلام المنصّة — فيظنّهما انقطاعين. ولا تُفقد معلومة بالإسكات:
      // العميل يُطلق `_handleDisconnect` **قبل** إضافة الخطأ في مسار `onError`
      // نفسه، فالحدثان متلازمان دائماً، وصوت الانقطاع يقع في المجرى الآخر.
      final isConnectionError = error.messageKey == 'connection_error';
      // **الصوت أولًا، ثم النطق بالمدة المقيسة.** الصوت هنا ليس ترفاً: كان
      // رفض `one_attack_locked` يقع **قبل أي بثّ** في الخادم، فلم يكن يصل
      // اللاعب شيء يُسمع إطلاقًا — لا إطلاق ولا رفض. والرمز الآن يحمل الحِمل
      // الزمني، والصوت يأتي من `onError` كما في كل رفض آخر.
      unawaited(
        _audioController.onError(error.messageKey, role: _snapshot.role),
      );
      if (!isConnectionError) {
        setState(() {
          _lastError = error.messageKey;
        });
        // **ومهلة الهجوم تُنطق بزمنها لا بجملة ثابتة.** «انتظر ثانيتين» وهو
        // بعد لم يمضِ عليه شيء، أو وقد مضى ثانية كاملة — فرق يقرّر هل يسحب
        // الآن أو ينتظر. والرقم يأتي من الخادم (`retryAfterMs`)، فإذا لم
        // يصل (خادم أقدم) بقيت الجملة العامّة كما كانت: لا انقطاع في العقد.
        if (error.messageKey == 'one_attack_locked') {
          final (key, values) = _attackLockText(error.retryAfterMs);
          final sec = (values['seconds'] as num?)?.toInt();
          final secCue = sec != null ? DarkIslandVoicePack.numberCue(sec) : null;
          _announceKey(
            key,
            values,
            AnnouncePriority.critical,
            secCue != null ? <String>[secCue, 'unit_attack_wait_seconds'] : null,
          );
        } else {
          final priority =
              (error.messageKey == 'wall_collision' ||
                      error.messageKey == 'engagement_disables_defense')
                  ? AnnouncePriority.critical
                  : AnnouncePriority.normal;
          _announceKey(_errorText(error.messageKey), const {}, priority);
        }
      }
    });
    // **هذا الاشتراك هو كل الفرق بين انقطاع يُسمَع وانقطاع صامت.** كان العميل
    // يُخطر `_connection` ولا أحد يسمع: والانقطاع النظيف (إغلاق بلا خطأ) لا
    // يُنتج خطأً فلا يقع **صوت الانقطاع**، فيحرّك اللاعب بلا أثر ولا نغمة —
    // وهو ع٦ بعينه.
    //
    // **⛔ ولا يُعلَن الاتصال نطقاً من اللعبة (ع١٧).** بلاغ اللاعب: «حالة الاتصال
    // من مسؤولية GamePlanet ولا تظهر في اللعبة». وهو محقّ: الاتصال **حالة
    // منصّة** لا حدث في العالم — والمنصّة تُعلنه في موضعها. وإعلانه هنا أيضاً
    // يعني أن اللاعب الكفيف يسمعه **مرّتين** لنفس الانقطاع، ويسمعه **داخل
    // اللعبة** التي طُلب منه ألا تُخبر عنه.
    //
    // **والصوت باقٍ لأنه ليس نطقاً.** يُنادى `onConnectionLost` أدناه، فيسمع
    // اللاعب **نغمة** الانقطاع بلا كلمة عربية. فالمعلومة تصل إلى من لا يرى
    // بالطريق التي تخصّ اللعبة (الصوت)، ويبقى **الكلام** للمنصّة. وهذا هو
    // الفصل الصحيح: اللعبة تُسمِع، والمنصّة تُخبر.
    _connectionSubscription = _client.connectionChanges.listen((connected) {
      if (!mounted) return;
      if (!connected) {
        setState(() {
          _connectionLost = true;
        });
        unawaited(_audioController.onConnectionLost());
        return;
      }
      // **والحالة تُصحَّح عند كل `true`، والإعلان وحده يُشترط بفقد سابق.**
      // فالاتصال الأول ليس «استعادة»، ونغمة الاستعادة كذلك كذبٌ على اللاعب.
      final wasLost = _connectionLost;
      setState(() {
        _connectionLost = false;
      });
      if (!wasLost) return;
      unawaited(_audioController.onConnectionRestored());
      // **والبصمة تُصفَّر عند العودة، فلا يُسكَت إعلان الموقع في غير موضعه.**
      // من انقطع عنه الاتصال فقد تتبّع مكانه، فإعادة سماع موقعه عند العودة
      // معلومة لا تكرار — ومنعُها كان سيجعل الإصلاح يُخفي معلومة يحتاجها.
      // **وهذا إعلانُ موقعٍ لا إعلانُ اتصال** — فيبقى، والمنصّة وحدها تُخبر
      // بالاتصال.
      _lastAnnouncedPosition = null;
    });
    if (_client.hasSnapshot) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_client.hasSnapshot) return;
        unawaited(_audioController.onSnapshot(_snapshot));
        _briefPlaneDropIfMissed(_snapshot);
        _syncPlaneDropCountdown(_snapshot);
      });
    }
    if (widget.enableConnection) {
      _connect();
    }
  }

  Future<void> _connect() async {
    if (_connecting) return;
    setState(() {
      _connecting = true;
    });
    try {
      // Spectator status comes from the shared Room member model. Gameplay
      // roles are assigned only by the owner's start action.
      final member = widget.room.members
          .where((item) => item.userId == widget.currentUserId)
          .firstOrNull;
      await _client.ensureConnected(spectator: member?.isListener == true);
      if (!mounted) return;
      setState(() {
        _connecting = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _connecting = false;
      });
    }
  }

  @override
  void dispose() {
    _snapshotSubscription?.cancel();
    _eventSubscription?.cancel();
    _errorSubscription?.cancel();
    _connectionSubscription?.cancel();
    // **ونبضات العدّاد تُلغى أولاً.** مؤقّت يعيش بعد `dispose` ينادي `_announce`
    // على `context` ميت — فإعلان لمباراة انتهت، أو استثناء في معالج لا أحد
    // يراه. ولا يكفي `mounted` وحده: الفحص يقع عند الانطلاق لا عند الجدولة.
    _planeDropTicker?.cancel();
    _planeDropTicker = null;
    _cancelAirdropUnlock(silent: true);
    // **والعميل لا يُغلق هنا.** الغرفة هي التي تملكه وتُغلقه عبر
    // `disposeForRoom`؛ ولو أغلقته اللوحة لانقطع الاتصال الذي تعتمد عليه
    // الغرفة نفسها (أزرار الإيقاف · إسكات الخلفية · حضور الأصدقاء). واللوحة
    // تُلغي اشتراكاتها وحدها ثم تنسحب.
    unawaited(_audioController.dispose());
    super.dispose();
  }

  void _toggleMode() {
    if (_snapshot.role != 'runner' && _snapshot.role != 'guardian') {
      _announceKey(
        _snapshot.role == 'spectator'
            ? 'أنت متفرج ولا تشارك في اللعب'
            : 'انتظر بدء المباراة واختيار الحارس',
      );
      return;
    }
    if (_snapshot.engagement != null && _snapshot.role == 'runner') {
      _announceKey('وضع الدفاع معطل أثناء الاشتباك');
      return;
    }
    final next = _mode == 'defense' ? 'attack' : 'defense';
    setState(() => _mode = next);
    unawaited(_audioController.onModeChanged(next));
    _announceKey(
      next == 'defense' ? 'تم تفعيل وضع الدفاع' : 'تم تفعيل وضع الهجوم',
    );
    // **ويُتبع بتلميح الإيماءات الصحيح لهذا الوضع.** وكان التلميح يُعلَن
    // بالحروف الأربعة بصيغة واحدة لا تتغيّر، فيكذب على هارب المرحلة ٥ (يقول
    // «للأعلى للإنقاذ» والأعلى يُخفيه) وعلى من في وضع الدفاع (يقول «للأعلى
    // للإنقاذ» والأعلى يُقدّمه). والتلميح الخاطئ أسوأ من غيابه: اللاعب الكفيف
    // لا يرى زرّاً ولا حالة، فينفّذ فعلاً لم يرده وهو يظنّ أنه نُصح به.
    _announceGestureHint();
  }

  /// يُعلن أفعال الإيماءات الأربعة **كما هي في هذه اللحظة**.
  ///
  /// **وهو الآن المنفذ الوحيد للتلميح داخل اللوحة** بعد إزالة صندوق الشرح
  /// وزرّ «كيف ألعب؟» بقرار المالك (انظر التعليق في `build`). ويُنادى من
  /// `_toggleMode` — أي في **اللحظة التي تتغيّر فيها الخريطة فعلاً**، وهي
  /// اللحظة التي يحتاجها اللاعب: من بدّل إلى الهجوم يجب أن يسمع أن الأعلى
  /// صار للإخفاء لا للإنقاذ.
  void _announceGestureHint() {
    final hints = _gestureHintList(AppStrings.of(context));
    if (hints.isEmpty) return;
    _announceCuesWithText(
      DarkIslandVoicePack.cuesForModeHint(
        mode: _mode,
        role: _snapshot.role,
        phase: _snapshot.phase,
        runnerCount: _snapshot.runnerCount,
      ),
      fallbackText: hints.join(' · '),
    );
  }

  List<String> _gestureHintList(AppStrings strings) {
    final parts = <String>[];
    for (final gesture in darkIslandGestureHintOrder) {
      final key = darkIslandGestureHintKey(
        gesture: gesture,
        mode: _mode,
        role: _snapshot.role,
        phase: _snapshot.phase,
        runnerCount: _snapshot.runnerCount,
      );
      if (key == null) continue;
      parts.add(_gestureHintText(strings, gesture, key));
    }
    return parts;
  }

  /// نصّ تلميح واحد: الاتجاه + فعله الحالي.
  ///
  /// **وهو مكتوب في اللوحة لا في `panel_rules.dart`** لأن القاعدة تُخرج
  /// `attack:rescue` — معنى يُقاس — واللغة شأن العرض. ولو أُخرج النصّ من القاعدة
  /// لَسقط الفحص على كل تعديل لغوي.
  ///
  /// **وكلٌّ من الرأس والكلمتين يمرّ بالمعجم (ع١٦).** كان هذا السطر يُركَّب
  /// بالعربية في الكود: `'اسحب $direction $action'`، فيخرج التلميح عربياً في
  /// اللغات الثلاث **وإن كانت الحاوية مُترجَمة**. والفرق أن العطل الأول
  /// (المفتاح الغائب) كان يُرى بمسحٍ نصّي، وهذا يخفى عنه: النصّ ليس مفتاحاً
  /// ناقصاً بل **نصّ لا يُطلَب من المعجم أصلاً**؛ فلا حارس مفاتيح يراه.
  /// ولذلك تُطلب الاتجاهات والأفعال وحدها ثم يُركَّب القالب المترجم.
  String _gestureHintText(AppStrings strings, String gesture, String key) {
    final direction = switch (gesture) {
      'up' => 'للأعلى',
      'down' => 'للأسفل',
      'left' => 'لليسار',
      _ => 'لليمين',
    };
    final action = switch (key) {
      'defense:move_forward' => 'للتقدّم',
      'defense:move_backward' => 'للتقهقر',
      'defense:next_region' => 'للمنطقة التالية',
      'attack:invisibility' => 'للإخفاء',
      'attack:rescue' => 'لإنقاذ هارب مشتَبك',
      'attack:attack' => 'للهجوم',
      'attack:speed' => 'للسرعة',
      _ => 'لتبديل الوضع',
    };
    return strings.text('اسحب {direction} {action}', {
      'direction': strings.text(direction),
      'action': strings.text(action),
    });
  }

  void _handleGesture(String gesture, int fingers) {
    if (fingers != 1 && fingers != 2) return;
    if (_snapshot.role != 'runner' && _snapshot.role != 'guardian') {
      _announceKey(
        _snapshot.role == 'spectator'
            ? 'أنت متفرج ولا تشارك في اللعب'
            : 'انتظر بدء المباراة واختيار الحارس',
      );
      return;
    }
    if (_snapshot.paused) return;
    if (_snapshot.started && _snapshot.planeDrop?.active == true) {
      if (gesture == 'down' &&
          _snapshot.role == 'runner' &&
          _snapshot.planeDrop?.jumped != true) {
        _client.jumpFromPlane();
      }
      return;
    }
    if (fingers == 2) {
      _handleTwoFingerGesture(gesture);
      return;
    }
    if (gesture == 'right') {
      _toggleMode();
      return;
    }
    if (_mode == 'defense') {
      switch (gesture) {
        case 'up':
          _client.moveForward();
          return;
        case 'down':
          _client.moveBackward();
          return;
        case 'left':
          _client.moveToNextRegion();
          return;
      }
      return;
    }
    switch (gesture) {
      case 'up':
        // **المرحلة وحدها تحدّد البطاقة — لا عدد الهاربين (RULES §3 و§7).**
        //
        // كان الشرط `phase >= 4 || runnerCount == 1`، فيُرسل الهارب الوحيد
        // `useInvisibility` في المراحل ١-٣ بينما الخادم يشترط `phase >= 4`
        // وحده ⇒ رفض `card_not_available` في كل مرة. واللاعب الكفيف لا يرى
        // بطاقةً غائبة ليكتشف التناقض: يسمع الرفض فقط، ويظنّ أن التحكم عطل.
        if (_snapshot.role == 'runner' && _snapshot.phase >= 4) {
          _client.useInvisibility();
        } else if (_snapshot.role == 'runner') {
          final targetId = _firstEngagedRunnerId;
          if (targetId == null) {
            unawaited(_audioController.onError('no_rescue_target', role: _snapshot.role));
            // **والجملة تقول الحقيقة في الحالتين، لأن الحالتين مختلفتان:**
            // هارب وحيد لا يملك من يُنقذه أصلاً، وهارب مع رفاق لا أحد منهم
            // مشتبَك الآن. وقول «لا يوجد هارب مشتَبك» للوحيد يجعله يبحث عن
            // رفيق لا وجود له؛ وقول «لا رفيق لك» لمن له رفاق يُخفيه عنهم.
            _announceKey(
              _snapshot.runnerCount > 1
                  ? 'لا يوجد هارب مشتَبك يحتاج إلى الإنقاذ'
                  : 'بطاقة الإنقاذ تُنقذ هارباً آخر، ولا يوجد معك هارب آخر. بطاقة الاختفاء تظهر في المرحلة الرابعة',
            );
          } else {
            unawaited(_audioController.onRescueStart());
            _client.useRescue(targetId);
          }
        } else {
          _client.useInvisibility();
        }
        return;
      case 'down':
        _client.useAttack();
        return;
      case 'left':
        _client.useSpeed();
        return;
    }
  }

  String? get _firstEngagedRunnerId {
    final engagement = _snapshot.engagement;
    return engagement?['runnerId'] as String?;
  }

  /// إجراءات السحب بإصبعين: الاستعلامات، عكس الاتجاه، وحجز المواجهة أو وقت التأثير.
  void _handleTwoFingerGesture(String gesture) {
    if (!_snapshot.started || _snapshot.paused || _snapshot.planeDrop?.active == true) {
      return;
    }
    switch (gesture) {
      case 'up':
        _runQuery(
          _snapshot.role == 'guardian'
              ? _client.queryRunners
              : _client.queryGuardian,
        );
        return;
      case 'down':
        if (_snapshot.role == 'runner') {
          if (_snapshot.runnerCount > 1) {
            _runQuery(_client.queryRunners);
          } else {
            unawaited(_audioController.onError('no_companions', role: _snapshot.role));
            _announceKey('أنت الهارب الوحيد في هذه المرحلة');
          }
        } else {
          _triggerPrimaryEffectQuery();
        }
        return;
      case 'left':
        _turnInPlace();
        return;
      case 'right':
        if (_snapshot.role == 'runner' &&
            _snapshot.phase == 4 &&
            _snapshot.engagement == null) {
          _client.claimEncounter();
        } else {
          _triggerPrimaryEffectQuery();
        }
        return;
    }
  }

  void _turnInPlace() {
    if (_snapshot.role != 'runner' && _snapshot.role != 'guardian') {
      _announceKey(
        _snapshot.role == 'spectator'
            ? 'أنت متفرج ولا تشارك في اللعب'
            : 'انتظر بدء المباراة واختيار الحارس',
      );
      return;
    }
    if (_snapshot.paused || _snapshot.planeDrop?.active == true) return;
    if (_snapshot.role == 'runner' && _snapshot.engagement != null) {
      unawaited(
        _audioController.onError(
          'engagement_disables_defense',
          role: _snapshot.role,
        ),
      );
      _announceKey('وضع الدفاع معطل أثناء الاشتباك');
      return;
    }
    if (_snapshot.direction == 'backward') {
      _client.turnForward();
    } else {
      _client.turnBackward();
    }
  }

  void _triggerPrimaryEffectQuery() {
    final hasSpeed = _snapshot.effects['speed'] == true;
    final hasInvis = _snapshot.effects['invisibility'] == true;
    if (!hasSpeed && !hasInvis) {
      unawaited(_audioController.onError('no_active_effect', role: _snapshot.role));
      _announceKey('لا يوجد تأثير مفعّل حالياً');
      return;
    }
    final String effect;
    if (hasSpeed && hasInvis) {
      effect = _lastQueriedEffect == 'invisibility' ? 'speed' : 'invisibility';
    } else {
      effect = hasInvis ? 'invisibility' : 'speed';
    }
    _lastQueriedEffect = effect;
    _runQuery(() => _client.queryEffectTime(effect));
  }

  bool _canClaimAirdropNear(DarkIslandSnapshot snapshot) {
    final airdrop = snapshot.airdrop;
    if (!snapshot.started ||
        snapshot.paused ||
        snapshot.winnerId != null ||
        snapshot.planeDrop?.active == true ||
        airdrop == null ||
        !airdrop.active) {
      return false;
    }
    if (snapshot.role != 'runner' && snapshot.role != 'guardian') {
      return false;
    }
    if (snapshot.role == 'runner' &&
        snapshot.runnerHealth != null &&
        snapshot.runnerHealth! <= 0) {
      return false;
    }
    return snapshot.region == airdrop.region &&
        snapshot.distance != null &&
        (snapshot.distance! - airdrop.distance).abs() <= 1;
  }

  void _startAirdropUnlock() {
    if (_isUnlockingAirdrop || !_canClaimAirdropNear(_snapshot)) return;
    setState(() {
      _isUnlockingAirdrop = true;
      _airdropUnlockProgress = 0.0;
    });
    unawaited(_audioController.playAirdropTicking());
    _airdropUnlockTimer?.cancel();
    var elapsedMs = 0;
    _airdropUnlockTimer = Timer.periodic(
      const Duration(milliseconds: 50),
      (timer) {
        elapsedMs += 50;
        if (!mounted || !_canClaimAirdropNear(_snapshot)) {
          _cancelAirdropUnlock(silent: true);
          return;
        }
        if (elapsedMs >= 1500) {
          timer.cancel();
          _airdropUnlockTimer = null;
          setState(() {
            _isUnlockingAirdrop = false;
            _airdropUnlockProgress = 0.0;
          });
          unawaited(_audioController.stopAirdropTicking());
          _client.claimAirdrop();
          return;
        }
        setState(() {
          _airdropUnlockProgress = (elapsedMs / 1500).clamp(0.0, 1.0);
        });
      },
    );
  }

  void _cancelAirdropUnlock({bool silent = false}) {
    _airdropUnlockTimer?.cancel();
    _airdropUnlockTimer = null;
    if (!_isUnlockingAirdrop) return;
    unawaited(_audioController.stopAirdropTicking());
    if (mounted) {
      setState(() {
        _isUnlockingAirdrop = false;
        _airdropUnlockProgress = 0.0;
      });
    } else {
      _isUnlockingAirdrop = false;
      _airdropUnlockProgress = 0.0;
    }
    if (!silent && mounted) {
      _announceKey('اضغط مطولاً لفتح صندوق الإمداد');
    }
  }

  void _handleDoubleTap() {
    if (_snapshot.paused) return;
    if (_snapshot.started && _snapshot.planeDrop?.active == true) {
      if (_snapshot.role == 'runner' && _snapshot.planeDrop?.jumped != true) {
        _client.jumpFromPlane();
        return;
      }
    }
    if (_snapshot.role != 'runner' && _snapshot.role != 'guardian') {
      _announceKey(
        _snapshot.role == 'spectator'
            ? 'أنت متفرج ولا تشارك في اللعب'
            : 'انتظر بدء المباراة واختيار الحارس',
      );
      return;
    }
    _announceStatusSummary();
  }

  void _announceStatusSummary() {
    final strings = AppStrings.of(context);
    if (_snapshot.paused) {
      _announceKey('تم إيقاف اللعبة مؤقتاً من قبل المالك');
      return;
    }
    if (_snapshot.started && _snapshot.planeDrop?.active == true) {
      if (_snapshot.role == 'runner' && _snapshot.planeDrop?.jumped == true) {
        _announceKey('تم الهبوط بنجاح! بانتظار اكتمال هبوط باقي الهاربين...');
      } else if (_snapshot.role == 'guardian') {
        _announceKey('أنت حارس الجزيرة، بانتظار هبوط الهاربين على الجزيرة...');
      } else {
        _announceKey('اسحب للأسفل أو انقر مرتين للنزول من الطائرة');
      }
      return;
    }
    final modeLabel = _mode == 'attack'
        ? strings.text('الهجوم')
        : strings.text('الدفاع');
    final directionLabel = _snapshot.direction == 'backward'
        ? strings.text('الخلف')
        : strings.text('الأمام');
    final parts = <String>[
      strings.text('المرحلة {phase} — الوضع: {mode}', {
        'phase': _snapshot.phase,
        'mode': modeLabel,
      }),
      if (_snapshot.region != null && _snapshot.distance != null)
        strings.text(
          'الموقع: المنطقة {region}، {distance} متر، الاتجاه: {direction}',
          {
            'region': _regionName(_snapshot.region),
            'distance': _snapshot.distance!,
            'direction': directionLabel,
          },
        ),
      strings.text('الحارسة: {strikes} ضربات متبقية', {
        'strikes': _snapshot.guardianHealth,
      }),
      if (_snapshot.runnerHealth != null)
        strings.text('ضرباتك المتبقية: {strikes}', {
          'strikes': _snapshot.runnerHealth!,
        }),
      if (_snapshot.effects['speed'] == true) strings.text('تأثير السرعة مفعّل'),
      if (_snapshot.effects['invisibility'] == true)
        strings.text('تأثير الاختفاء مفعّل'),
      if (_canClaimAirdropNear(_snapshot))
        strings.text('صندوق الإمداد أمامك! اضغط مطولاً لفك القفل')
      else if (_snapshot.airdrop?.active == true &&
          _snapshot.region == _snapshot.airdrop!.region &&
          _snapshot.distance != null)
        strings.text('صندوق الإمداد على بعد {distance} متراً', {
          'distance': (_snapshot.distance! - _snapshot.airdrop!.distance).abs(),
        }),
    ];
    _announceCuesWithText(
      DarkIslandVoicePack.cuesForStatusSummary(
        phase: _snapshot.phase,
        mode: _mode,
        region: _snapshot.region,
        distance: _snapshot.distance,
        direction: _snapshot.direction,
        guardianHealth: _snapshot.guardianHealth,
        runnerHealth: _snapshot.runnerHealth,
        speedActive: _snapshot.effects['speed'] == true,
        invisibilityActive: _snapshot.effects['invisibility'] == true,
        airdropNear: _canClaimAirdropNear(_snapshot),
      ),
      fallbackText: parts.join(' · '),
    );
  }

  /// إعلان سريع ومختصر لجميع الإيماءات عند الضغط المطول خارج نطاق الإمداد،
  /// حتى يسترجع اللاعب التحكم الصوتي دون مغادرة المباراة.
  void _announceAllGestureHelp() {
    _announceKey(
      'إصبع واحد: أعلى وأسفل ويسار حسب الوضع، ويمين لتبديل الدفاع والهجوم. إصبعان: أعلى للرادار، أسفل للرفاق أو التأثير، يسار لعكس الاتجاه، يمين لحجز المواجهة أو وقت التأثير. نقر مرتين لقراءة الحالة، وضغط مطول لفتح صندوق الإمداد عند الاقتراب.',
    );
  }

  String _commandLabelKey(String hintKey) => switch (hintKey) {
    'defense:move_forward' => 'تقدّم',
    'defense:move_backward' => 'تقهقر',
    'defense:next_region' => 'المنطقة التالية',
    'attack:invisibility' => 'إخفاء',
    'attack:rescue' => 'إنقاذ',
    'attack:attack' => 'هجوم',
    'attack:speed' => 'سرعة',
    _ => 'تبديل الوضع',
  };

  /// إجراءات قارئ الشاشة (TalkBack Custom Actions) على سطح اللعب الموحد:
  /// تجمع أوامر اللعب والاستعلام وعكس الاتجاه وحجز المواجهة في عقدة واحدة
  /// بدون أي أزرار متناثرة.
  Map<CustomSemanticsAction, VoidCallback> _buildCustomSemanticsActions(
    AppStrings strings,
  ) {
    final actions = <CustomSemanticsAction, VoidCallback>{};
    for (final gesture in darkIslandGestureHintOrder) {
      final hintKey = darkIslandGestureHintKey(
        gesture: gesture,
        mode: _mode,
        role: _snapshot.role,
        phase: _snapshot.phase,
        runnerCount: _snapshot.runnerCount,
      );
      if (hintKey == null) continue;
      actions[CustomSemanticsAction(label: strings.text(_commandLabelKey(hintKey)))] =
          () => _handleGesture(gesture, 1);
    }
    if (_snapshot.role != 'runner' || _snapshot.engagement == null) {
      actions[CustomSemanticsAction(label: strings.text('عكس الاتجاه'))] =
          _turnInPlace;
    }
    if (_snapshot.role == 'runner') {
      actions[CustomSemanticsAction(label: strings.text('أين الحارسة؟'))] =
          () => _runQuery(_client.queryGuardian);
    }
    if (_snapshot.role == 'runner' &&
        _snapshot.phase == 4 &&
        _snapshot.engagement == null) {
      actions[CustomSemanticsAction(label: strings.text('حجز المواجهة'))] =
          () => _client.claimEncounter();
    }
    if (_snapshot.role == 'guardian') {
      actions[CustomSemanticsAction(label: strings.text('أين الهاربون؟'))] =
          () => _runQuery(_client.queryRunners);
    }
    if (_snapshot.role == 'runner' && _snapshot.runnerCount > 1) {
      actions[CustomSemanticsAction(label: strings.text('أين الرفاق؟'))] =
          () => _runQuery(_client.queryRunners);
    }
    if (_snapshot.effects['speed'] == true) {
      actions[CustomSemanticsAction(label: strings.text('كم يتبقى من زيادة السرعة؟'))] =
          () => _runQuery(() => _client.queryEffectTime('speed'));
    }
    if (_snapshot.effects['invisibility'] == true) {
      actions[CustomSemanticsAction(label: strings.text('كم يتبقى من الاختفاء؟'))] =
          () => _runQuery(() => _client.queryEffectTime('invisibility'));
    }
    if (_canClaimAirdropNear(_snapshot)) {
      actions[CustomSemanticsAction(label: strings.text('فك قفل صندوق الإمداد'))] =
          () => _client.claimAirdrop();
    }
    actions[CustomSemanticsAction(label: strings.text('دليل الإيماءات السريع'))] =
        _announceAllGestureHelp;
    return actions;
  }

  void _handleEvent(DarkIslandEvent event) {
    if (!mounted) return;
    unawaited(
      _audioController.onEvent(
        event,
        currentUserId: widget.currentUserId,
        canRunnerAttack: !_isSpectator && _snapshot.role == 'runner',
      ),
    );
    if (event.name == 'started' ||
        event.name == 'game_stopped' ||
        event.name == 'game_paused') {
      _dismissResultDialog();
      _cancelAirdropUnlock(silent: true);
    }
    if (event.name == 'started' || event.name == 'game_stopped') {
      setState(() {
        _mode = 'defense';
        _lastError = null;
        _lastAnnouncedPosition = null;
        _lastBeaconGap = null;
        _attackLaunchedJustAnnounced = false;
        _lastQueriedEffect = null;
      });
    }
    if (event.name == 'engagement_started' &&
        event.data['runnerId'] == widget.currentUserId &&
        _mode != 'attack') {
      setState(() {
        _mode = 'attack';
        _lastError = null;
      });
    }
    if (event.name == 'turned' &&
        event.data['userId'] == widget.currentUserId &&
        _lastError != null) {
      setState(() {
        _lastError = null;
      });
    }
    // **نهاية المباراة: نافذة النظام وصوتها (ع١٦).**
    // و`winnerId` مسندٌ خادمي سلطوي، فيُقارَن بهوية اللاعب لا بدوره — ولو
    // حُكم بالدور لَسمع الفائز صوت الخسارة في مباراة فاز بها.
    if (event.name == 'match_won') {
      unawaited(
        _showMatchResult(
          won: event.data['winnerId'] == widget.currentUserId,
        ),
      );
    }
    if (event.name == 'game_stopped' || event.name == 'game_paused') {
      final audio = ref.read(audioFeedbackProvider);
      unawaited(audio.stopImportedGameEffects());
      unawaited(audio.stopImportedGameLoop());
      // **والاسم `play` لا `playSystemSound`:** كتبتها الجلسة السابقة باسم
      // غير موجود، فكان الملف **لا يُترجم أصلاً** — و«فلتر» ١٦ ملف اختبار
      // سقط عند التحميل. والتحليل المنفرد لملف آخر لم يكشفه.
      unawaited(audio.play(AppSound.gameStopped));
    }
    // **وصوت الاستئناف تكافؤاً مع حجر ورقة مقص** (وهو المرجع الذي طلبه المالك):
    // الإيقاف يسمع صوته، فالاستئناف بلا صوت يجعل العودة صامتة — وهي اللحظة
    // التي يحتاج فيها اللاعب الكفيف أن يعرف أن اللعب عاد فعلاً لا أن الصمت
    // استمرّ. والصوت نفسه الذي تُعلنه بداية المباراة.
    if (event.name == 'game_resumed') {
      unawaited(ref.read(audioFeedbackProvider).play(AppSound.gameStarted));
    }
    final eventUserId = event.data['userId'] as String?;
    if ((event.name == 'moved' ||
            event.name == 'region_changed' ||
            event.name == 'runner_jumped' ||
            event.name == 'airdrop_claimed' ||
            event.name == 'runner_attack_launched' ||
            event.name == 'guardian_attack_launched') &&
        _lastError != null &&
        (eventUserId == widget.currentUserId ||
            event.data['attackerId'] == widget.currentUserId ||
            event.data['guardianId'] == widget.currentUserId)) {
      setState(() {
        _lastError = null;
      });
    }
    if ((event.name == 'moved' ||
            event.name == 'region_changed' ||
            event.name == 'runner_jumped') &&
        eventUserId == widget.currentUserId) {
      _positionAnnouncedByEvent = true;
    }
    // **`started` وحده يُعلن تعليمات الإنزال مرّة واحدة.** فيُثبَّت العلم هنا
    // أيضاً — وإلا أعلنها مسار اللقطة ثانيةً بعد ميلي ثانية، وهو إعلانان
    // لجملة واحدة يسمعهما اللاعب كتكرار لا كتأكيد.
    if (event.name == 'started') _planeDropBriefed = true;
    // **قرار إعلان الهجوم يُتّخذ في موضع واحد (ع١٣).**
    //
    // السبب: الخادم يُصدر `runner_attack_launched` و`guardian_damaged` **في
    // دفعة واحدة** (`emitEvents`، `match.js:1174`)، وكذلك `guardian_attack_launched`
    // و`runner_struck_by_guardian`. فلو أعلن كلٌّ نصّه لسمع اللاعب **جملتين
    // متلاحقتين عن ضربة واحدة** — والجملة الثانية تصل غالباً قبل أن يُكمل
    // قارئ الشاشة الأولى، فيُقطَع الكلام ويسمع أثراً لا معنى.
    //
    // والحلّ **دمجٌ لا إسكات**: يُعلَن حدث الإطلاق وحده لأن نصّه صار يحمل
    // الضرر والصحّة المتبقية (وهو ما كان في الحدث الثاني)، ويُسكَت الثاني.
    // فالمعلومة تصل كاملة في نطقٍ واحد. وهذا يخالف «احذف المكرّر»: لو حُذف
    // نصّ الإطلاق لبقيت الحصيلة بلا **فاعل** — واللاعب يعرف أنه أُصيب ولا
    // يعرف من أصابه، وهو نصف المعلومة في لعبة مواجهة.
    if ((event.name == 'guardian_damaged' && _attackLaunchedJustAnnounced) ||
        (event.name == 'runner_struck_by_guardian' &&
            _attackLaunchedJustAnnounced) ||
        (event.name == 'match_won' && !_isSpectator)) {
      // نتائجُ هجوم أعلناه للتوّ، أو نهاية مباراة أُعلن حكمها الشخصي في _showMatchResult.
    } else {
      final text = _eventText(event);
      if (text.key.isNotEmpty) {
        final voiceCues = DarkIslandVoicePack.cuesForEvent(
          eventName: event.name,
          data: event.data,
          currentUserId: widget.currentUserId,
          currentRole: _isSpectator ? 'spectator' : _snapshot.role,
          guardianUserId: _guardianUserId,
        );
        _announceKey(
          text.key,
          text.values,
          _priorityForEvent(event),
          voiceCues,
        );
      }
    }
    _attackLaunchedJustAnnounced = event.name == 'runner_attack_launched' ||
        event.name == 'guardian_attack_launched';
    if (event.name == 'invisibility_activated' ||
        event.name == 'speed_activated' ||
        event.name == 'runner_jumped' ||
        event.name == 'airdrop_spawned' ||
        event.name == 'airdrop_claimed' ||
        event.name == 'airdrop_expired' ||
        event.name == 'botAdded' ||
        event.name == 'botRemoved' ||
        event.name == 'botRoomBanned' ||
        event.name == 'botRoomUnbanned') {
      setState(() {});
    }
  }

  /// هل المستخدم **متفرّج** لا لاعب؟ مصدرٌ واحد للحقيقة يقرؤه موضعان:
  /// إخفاء اللوحة في `build`، واختيار صوت نتيجة المباراة.
  ///
  /// **والشرط الثالث (`runner` بلا حياة) دفاعٌ مقصود ولا يُحذف.**
  ///
  /// بعد توحيد مسارات الإقصاء صار الخادم يضبط الدور `spectator` عند الإقصاء،
  /// فلم يبقَ يُرسل `role: 'runner'` مع `health <= 0`. فيبدو الشرط الثالث
  /// زائداً — **وهو ليس كذلك**: الخادم والعميل يُنشَران منفصلين، وعميل جديد
  /// على خادم لم يُحدَّث بعد يستقبل الشكل القديم بالضبط (الدور `runner`
  /// والحياة صفر)، فبلا هذا الشرط تظهر اللوحة كاملة لمن أُقصى فيصطدم بكل
  /// زرّ بـ`player_eliminated`. فحذفه «تنظيفاً» يكسر التحديث الجزئي.
  bool get _isSpectator {
    final member = widget.room.members
        .where((item) => item.userId == widget.currentUserId)
        .firstOrNull;
    return member?.isListener == true ||
        _snapshot.role == 'spectator' ||
        (_snapshot.role == 'runner' &&
            _snapshot.runnerHealth != null &&
            _snapshot.runnerHealth! <= 0);
  }

  /// **نافذة نتيجة المباراة وصوتها — وحدة واحدة لا تُفكَّك (ع١٦).**
  ///
  /// **العطل الذي أُغلق هنا:** كانت جزيرة الظلام تنتهي **بلا** إشارة نتيجة
  /// شخصية. يُسمع صوتُ الجزيرة الخاص (`win_runner.wav`/`win_guardian.wav`)
  /// **للجميع** — وهو يعلن أن مباراةً انتهت ومن فاز، **لا** هل فزتُ أنا. فاللاعب
  /// الكفيف لا يجد ما يعرف به نتيجته، بخلاف حجر ورقة مقص وكرة الهدف و٩٩ التي
  /// تشغّل `AppSound.gameWin`/`gameLoss` وتعرض النافذة نفسها.
  ///
  /// **والعنوانان والصوتان من نظام اللعبة المشترك**، لأن اللاعب يتعلّم صوتاً
  /// واحداً وعنوانين فيعرف بهما النتيجة في **كل** لعبة. ولو اخترعت كل لعبة
  /// صوتاً وعنواناً خاصّين لصار عليه أن يتعلّم كل لعبة من جديد — وهو عكس غرض
  /// تطبيق موجَّه لقارئ الشاشة.
  ///
  /// **والحكم من معرّف الفائز الخادمي مقابل `currentUserId`** — لا من الدور ولا
  /// من نصّ رسالة. ولو حُكم بالدور لَسمع الفائز صوت الخسارة في مباراة فاز بها.
  ///
  /// **وصوت الجزيرة الخاص باقٍ ولا يُحذف:** أقرّه المالك صريحاً (يُسمع للجميع
  /// ونوعه يتبع دور الفائز)، وهو يعلن **النتيجة العلنية** بينما هذا الصوت يعلن
  /// **نتيجة السامع نفسه** — معلومتان مختلفتان لا مكرّرتان.
  void _dismissResultDialog() {
    final dialogCtx = _resultDialogContext;
    _resultDialogContext = null;
    if (dialogCtx != null && dialogCtx.mounted) {
      Navigator.of(dialogCtx).pop();
    }
  }

  Future<void> _showMatchResult({required bool won, String? detail}) async {
    if (!mounted) return;
    // **والمتفرّج لا نافذة نتيجة له:** «مبروك الفوز» و«حظ موفق في المرة القادمة»
    // حكمان على مباراة لم يلعبها، وإسماعه أحدهما معلومةٌ كاذبة — وصوتُ خسارةٍ
    // بلا خسارة أسوأ من الصمت. ويكفيه ما أُعلن نصّاً عن انتهاء المباراة والفائز.
    if (_isSpectator) {
      unawaited(ref.read(audioFeedbackProvider).play(AppSound.gameStopped));
      return;
    }
    _dismissResultDialog();
    final strings = AppStrings.of(context);
    final title = strings.text(won ? 'مبروك الفوز' : 'حظ موفق في المرة القادمة');
    unawaited(
      ref.read(audioFeedbackProvider).play(
        won ? AppSound.gameWin : AppSound.gameLoss,
      ),
    );
    _announceKey(
      won ? 'مبروك الفوز' : 'حظ موفق في المرة القادمة',
      const {},
      AnnouncePriority.critical,
    );
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        _resultDialogContext = dialogContext;
        return AlertDialog(
          title: Text(title),
          content: detail == null ? null : Text(detail),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(strings.text('إغلاق')),
            ),
          ],
        );
      },
    );
    _resultDialogContext = null;
  }

  /// يبني **مفتاح المعجم وقيمه**، ولا يبني نصاً معروضاً.
  ///
  /// والفرق جوهري: لو أُعيد النصّ العربي جاهزاً من هنا لَما مرّ بالترجمة أبداً
  /// — تُستدعى هذه الدالة عند وصول الحدث لا عند الرسم، و`context` هنا ليس
  /// موضع عرض. فالمفتاح يُخزَّن، و`AppStrings` يحلّه في `_announceKey` حيث
  /// السياق متاح. وهذا هو عطل «لعبة تُعرض عربية لكل اللاعبين ولا يفشل فحص».
  ///
  /// وكل نصّ عربي في هذه الدالة **مفتاح معجم لا واجهة**، ووسمُها التالي هو
  /// ما يُبلّغ الحارس بذلك — وإلا عدّ المفاتيح نصاً معروضاً بلا ترجمة.
  // i18n-key: يُحلّ في موضع العرض
  ({String key, Map<String, Object?> values}) _eventText(
    DarkIslandEvent event,
  ) {
    const none = (key: '', values: <String, Object?>{});
    final data = event.data;
    final eventUserId = data['userId'] as String?;
    switch (event.name) {
      // ── أوامر المالك على المباراة (قرار المالك: «مثل بقية الألعاب») ─────
      //
      // **وثلاثتها تُعلَن لكل من في الغرفة، لا للمالك وحده.** فمن أُوقفت
      // مباراته فجأةً يحتاج أن يعرف **أنها توقّفت** لا أنها سقطت: بلا إعلان
      // يسمع الصمت فيظنّ عطلاً، ويعيد الإيماءة، ويشكو من «لعبة لا تستجيب».
      //
      // **والمفاتيح الثلاثة موجودة أصلاً** في معجم مباراة حجر ورقة مقص
      // (`rps_match.dart`) ومترجمة في اللغات الأربع — فلا تُكرَّر هنا. وهذا
      // هو نفس مبدأ المعجم: **المتخصّص لا يُعيد تعريف مفتاح يملكه غيره**،
      // ولو أُضيفت نسخة هنا لصار للعبارة الواحدة مصدران يفترقان عند أول تعديل.
      case 'game_paused':
        return (key: 'تم إيقاف اللعبة مؤقتاً من قبل المالك', values: const {});
      case 'game_resumed':
        return (key: 'تم استئناف اللعبة', values: const {});
      case 'game_stopped':
        return (key: 'تم إنهاء المباراة', values: const {});
      case 'started':
        final guardianId = data['guardianId'] as String?;
        // **ويُحفظ معرّف الحارس لزمن المباراة (ع١٣).** حدث `started` هو الموضع
        // الوحيد الذي يحمل `guardianId`؛ واللقطة لا تحمله (لا في `snapshotFor`
        // على الخادم ولا في `DarkIslandSnapshot` بالعميل). وبلا حفظه لا يستطيع
        // العميل أن يعرف **أهو المستهدَف** حين يصل حدث هجوم — فيُعلن التحذير
        // لكل من ليس المهاجم، والمتفرّج وهارب آخر لم يُهجَما. فالحفظ شرطُ صدق
        // الإعلان لا تخزيناً زائداً.
        _guardianUserId = guardianId;
        if (guardianId == widget.currentUserId) {
          return (
            key: 'أنت حارس الجزيرة، بانتظار هبوط الهاربين على الجزيرة...',
            values: const {},
          );
        }
        final spectatorIds = (data['spectatorIds'] as List?)
            ?.whereType<String>()
            .toList();
        final runnerIds = (data['runnerIds'] as List?)
            ?.whereType<String>()
            .toList();
        if (_isSpectator ||
            (spectatorIds != null &&
                spectatorIds.contains(widget.currentUserId)) ||
            (runnerIds != null &&
                !runnerIds.contains(widget.currentUserId))) {
          return none;
        }
        // **والمدة تُشتقّ من موعد الخادم لا من رقم في المعجم.** والحدث يحمل
        // `planeDrop.endsAt` (أرسله `startMatch`)، فيُحسب المتبقّي منه. وكان
        // النصّ يقول «١٠ ثوانٍ» مكتوبةً بينما المدة يملكها الخادم — فقيمة في
        // موضعين، وتغيير أحدهما يجعل الإعلان يكذب بلا أن يفشل فحص.
        final dropEndsAt = (data['planeDrop'] as Map?)?['endsAt'] as num?;
        return (
          key: 'لقد وصلت إلى الجزيرة، يرجى النزول من الطائرة خلال {seconds} ثوانٍ',
          values: {
            'seconds': darkIslandPlaneDropSecondsLeft(
              endsAt: dropEndsAt?.toInt(),
              nowMs: DateTime.now().millisecondsSinceEpoch,
            ),
          },
        );
      case 'runner_jumped':
        if (eventUserId == widget.currentUserId) {
          // **وتُعلَن الحماية, لأنها سبب عدم وصول أي هجوم بعده.** اللاعب الذي
          // نزل ثم لم يُصب لا يعرف أيقترب أمن أم أن هجوم الحارسة لا يصل —
          // وإعلان التحصين يحوّل «لا شيء يحدث» إلى معلومة.
          return (
            key: 'هبطت في المنطقة {region}، {distance} متر. لديك لحظتان محميتان',
            values: {
              'region': _regionName(data['region'] as String?),
              'distance': (data['distance'] as num?)?.toInt() ?? 0,
            },
          );
        }
        return (
          key: 'نزل الهارب {runner} إلى الجزيرة',
          values: {'runner': _displayNameFor(eventUserId)},
        );
      case 'plane_drop_ended':
        return (
          key: 'اكتمل الإنزال الجوي، بدأت المطاردة!',
          values: const {},
        );
      // ── انقطاع لاعب وعودته (د٥) ─────────────────────────────────────────
      //
      // **والخادم كان يكتب `connected = false` ويحفظه صامتاً** (انظر
      // `_removeClient` في `match.js`)، فلا يعرف أحد أن مباراةً صارت ناقصة:
      // الهارب المنتظر للإنقاذ لا يعرف أن رفيقه خرج، والحارس يطارد هدفاً لا
      // يتحرك، واللعبة تبدو «متجمّدة» بلا سبب مسموع — وهو أسوأ من الخبر نفسه.
      //
      // **ولا يُعلَن للاعب نفسه:** `eventUserId == currentUserId` يعني أن
      // مقبسه هو المنقطع، وهو لن يستقبل الحدث أصلاً؛ والحماية هنا للنسخة
      // الاحتياطية (مقبس مكرّر يُغلق بينما اللاعب متصل بمقبس آخر) — وإلا
      // سمع «انقطع اتصالك» وهو يلعب.
      case 'player_disconnected':
        if (eventUserId == null || eventUserId == widget.currentUserId) {
          return none;
        }
        return (
          // i18n-key: يُحلّ في موضع العرض
          key: 'انقطع اتصال {player}',
          values: {'player': _displayNameFor(eventUserId)},
        );
      case 'member_reconnected':
        if (eventUserId == null || eventUserId == widget.currentUserId) {
          return none;
        }
        return (
          // i18n-key: يُحلّ في موضع العرض
          key: 'عاد {player} إلى المباراة',
          values: {'player': _displayNameFor(eventUserId)},
        );
      case 'region_changed':
        if (eventUserId != widget.currentUserId) return none;
        // **والمتر يُعلَن مع المنطقة.** القواعد (`RULES.ar.md` §2) تقول صراحةً
        // إن الانتقال يُعلن «اسم المنطقة فقط»، وكان ذلك صواباً حين كان الانتقال
        // **يُصفّر المتر**: لا شيء يُقال. وبعد إصلاح التصفير صار المتر **يحمل
        // معناه** — ولاعب كفيف ينتقل إلى منطقة جديدة ويعود إلى المتر نفسه لم
        // يكن يعرف أنه في منطقة جديدة أصلاً لولا ذكر الرقم. فالحذف هنا كان
        // سيكتم المعلومة الجديدة التي أنشأها الإصلاح.
        final distance = (data['distance'] as num?)?.toInt();
        if (distance == null) {
          return (
            // i18n-key: يُحلّ في موضع العرض
            key: 'المنطقة {region}',
            values: {'region': _regionName(data['region'] as String?)},
          );
        }
        return (
          // i18n-key: يُحلّ في موضع العرض
          key: 'المنطقة {region}، {distance} متر',
          values: {
            'region': _regionName(data['region'] as String?),
            'distance': distance,
          },
        );
      case 'moved':
        if (eventUserId != widget.currentUserId) return none;
        return (
          key: 'المنطقة {region}، {distance} متر',
          values: {
            'region': _regionName(data['region'] as String?),
            'distance': (data['distance'] as num?)?.toInt() ?? 0,
          },
        );
      case 'turned':
        if (eventUserId != widget.currentUserId) return none;
        final direction = data['direction'] as String?;
        return (
          // i18n-key: يُحلّ في موضع العرض
          key: direction == 'backward' ? 'تواجه الخلف الآن' : 'تواجه الأمام الآن',
          values: const {},
        );
      case 'wall_collision':
        return (key: 'حاجز أمامك', values: const {});
      // **بداية الهجوم كان لها صوتٌ بلا كلام (ع١٣).**
      //
      // الحدثان يُبثّان إلى كل من في الغرفة (`broadcastEvent`)، وكان لهما
      // أصل صوتي مربوط في `_audioController` (`runner_attack_launch.wav` و
      // `guardian_attack_launch.wav`) — **ولا حالة نصّ واحد هنا**. والأثر في
      // لعبة موجَّهة لقارئ الشاشة أن الطرف المستهدَف يسمع طقّةً لا تحمل معلومة:
      // لا يعرف أنها هجمةٌ عليه، ولا من صاحبها، ولا أيّ بطاقة أُحرقت. والفرق
      // بين «صوت الهجوم» و«العلم بالهجوم» هو الفرق بين تنبيهٍ وضجيج.
      //
      // والصياغة **تتغيّر بتغيّر موقع السامع** لأن الجملة الواحدة لا تُخبر
      // ثلاثة مواضع مختلفة: المهاجم يحتاج تأكيداً لفعله، والهدف يحتاج تحذيراً
      // ومن يُنذره، والمراقب يحتاج خبراً فقط. وهذا هو نفس مبدأ `_effectEnded`
      // أدناه: موضع المعلومة في الجملة يتبع موقع السامع لا تفضيلاً أسلوبياً.
      case 'runner_attack_launched': {
        final attackerId = data['attackerId'] as String?;
        final damage = (data['damage'] as num?)?.toInt() ?? 0;
        if (attackerId == widget.currentUserId) {
          return (
            key: 'أطلقت هجومك على {target}، الضرر {damage}',
            values: {
              'target': _displayNameFor(_guardianUserId),
              'damage': damage,
            },
          );
        }
        // **«يهاجمك» لا تُقال إلا لمن وقع عليه الهجوم فعلاً.** والهارب يهاجم
        // الحارس دائماً، فالمستهدَف هو الحارس وحده. ولو أُعلنت جملة التحذير
        // لكل من ليس المهاجم لسمعها **المتفرّج** (وهو متصل ومستقبِل للأحداث
        // رغم إخفاء اللوحة عنه) ولسمعها **هارب آخر** في الغرفة — وكلاهما لم
        // يُهجَم. فالإعلان كان سيكذب على من لا يُقصَد، وهو أسوأ من الصمت.
        final isTarget = _guardianUserId == widget.currentUserId;
        if (isTarget) {
          return (
            key: '{attacker} يهاجمك الآن، الضرر المتوقّع {damage}',
            values: {
              'attacker': _displayNameFor(attackerId),
              'damage': damage,
            },
          );
        }
        return (
          key: 'الهارب {runner} يهاجم الحارسة، الضرر {damage}',
          values: {
            'runner': _displayNameFor(attackerId),
            'damage': damage,
          },
        );
      }
      case 'guardian_attack_launched': {
        final guardianId = data['guardianId'] as String?;
        // **والتمييز هنا بالسامع لا بالفاعل وحده:** الحارس نفسه يستقبل هذا
        // الحدث لمّا يُطلق (فيؤكَّد له فعله)، **ويستقبله أيضاً** إذا كان هناك
        // حارس آخر في الغرفة (فيُحذَّر). والحقل `guardianId` هو الفاعل في
        // الحالتين، فالتمييز لا يكون إلا بمقارنته بمن يستمع الآن.
        final target = data['runnerId'] as String?;
        if (guardianId == widget.currentUserId) {
          return (
            key: 'انطلقت هجمتك، صحة {target} المتبقية {remaining}',
            values: {
              'target': _displayNameFor(target),
              'remaining': (data['remainingHealth'] as num?)?.toInt() ?? 0,
            },
          );
        }
        final remaining = (data['remainingHealth'] as num?)?.toInt() ?? 0;
        if (target == widget.currentUserId) {
          return (
            key: '{guardian} هاجمك، صحتك المتبقية {remaining}',
            values: {
              'guardian': _displayNameFor(guardianId),
              'remaining': remaining,
            },
          );
        }
        return (
          key: '{guardian} هاجم {runner}، صحته المتبقية {remaining}',
          values: {
            'guardian': _displayNameFor(guardianId),
            'runner': _displayNameFor(target),
            'remaining': remaining,
          },
        );
      }
      case 'runner_struck_by_guardian': {
        final runnerId = data['runnerId'] as String?;
        final remaining = (data['remainingHealth'] as num?)?.toInt() ?? 0;
        if (runnerId == widget.currentUserId) {
          return (
            key: 'تلقت الضربة، صحتك المتبقية {remaining}',
            values: {'remaining': remaining},
          );
        }
        return (
          key: 'الهارب {runner} تلقّى الضربة، صحته المتبقية {remaining}',
          values: {
            'runner': _displayNameFor(runnerId),
            'remaining': remaining,
          },
        );
      }
      case 'guardian_damaged':
        return (
          key: 'أصيبت الحارسة، الضرر المتبقي {strikes}',
          values: {'strikes': (data['remaining'] as num?)?.toInt() ?? 0},
        );
      case 'runner_struck': {
        final runnerId = data['runnerId'] as String?;
        final strike = (data['strike'] as num?)?.toInt() ?? 0;
        if (runnerId == null || runnerId == widget.currentUserId) {
          return (
            key: 'الضربة {strike}، الضربة التالية بعد ثانيتين',
            values: {'strike': strike},
          );
        }
        return (
          // i18n-key: يُحلّ في موضع العرض
          key: 'الهارب {runner} تلقّى الضربة {strike}',
          values: {
            'runner': _displayNameFor(runnerId),
            'strike': strike,
          },
        );
      }
      // ── الاشتباك: **أخطر لحظة في اللعبة، وصيغتها كانت ناقصة** ──────────
      //
      // **العطل المقيس:** كانت الجملة «بدأ الاشتباك، وضع الدفاع معطل» تحمل
      // **نصف** ما يحتاجه اللاعب في هذه اللحظة بالضبط. والقواعد
      // (`RULES.ar.md` §3) تقول إن الهارب أثناء الاشتباك:
      //
      //   1. **لا يستطيع الحركة** (`move` تردّ `engagement_disables_defense`)،
      //   2. **لا يستطيع تغيير الاتجاه**،
      //   3. **لا يستطيع العودة إلى وضع الدفاع**،
      //   4. **ويُسمح له ببطاقة الهجوم على الحارسة وحدها**.
      //
      // فالجملة القديمة أخبرته بالممنوع (الدفاع) **ولم تخبره بالممكن**. والقياس
      // على الأثر: اللاعب الكفيف لا يرى مؤشرًا ولا زرًّا معطّلًا، فيسحب للأعلى
      // للحركة (وهي محجوبة) أو لليسار (محجوبة)، ولا يسمع إلا جرس الرفض — ثم
      // تصل الضربات الثلاث في ست ثوانٍ ويموت. فهو في اللحظة الوحيدة التي
      // يحتاج فيها أن يعرف **الفعل الوحيد الناجح** لا يعرفه.
      //
      // **وأخطر ما في الأمر أن الجملة كانت تُطمئن:** «وضع الدفاع معطل» تُقرأ
      // كأنها ملاحظة على وضع، لا كإنذار على حياة. ولا تُذكر المهلة القاتلة
      // (ضربة كل ثانيتين) ولا اتجاه الخروج الوحيد.
      //
      // **فالصيغة الجديدة تقول ما يفعله اللاعب الآن**، بالمبدأ نفسه المتّبع في
      // إصلاح رفض الهجوم أعلاه: الجملة التي لا تنتهي بفعل ممكن تُترك اللاعب
      // يدور في حلقة. والترتيب مقصود: الحكم أولًا (لا تتحرك)، ثم القتل القادم
      // (ضربة كل ثانيتين)، ثم **المخرج** (اسحب للأسفل). والمخرج آخرًا لأنه
      // آخر ما يُسمع فيُحفظ.
      case 'engagement_started': {
        final runnerId = data['runnerId'] as String?;
        if (runnerId == null || runnerId == widget.currentUserId) {
          return (
            key: 'اشتباك! لا تستطيع الحركة. هجمتك المضادة تردّ الحارس 5 أمتار — اسحب للأسفل للهجوم',
            values: const {},
          );
        }
        if (_snapshot.role == 'guardian' ||
            _guardianUserId == widget.currentUserId) {
          return (
            // i18n-key: يُحلّ في موضع العرض
            key: 'أمسكت بـ {runner} في الاشتباك! اسحب للأسفل للهجوم',
            values: {'runner': _displayNameFor(runnerId)},
          );
        }
        return (
          // i18n-key: يُحلّ في موضع العرض
          key: 'اشتبك الحارس مع {runner}!',
          values: {'runner': _displayNameFor(runnerId)},
        );
      }
      case 'engagement_ended': {
        final reason = data['reason'] as String?;
        final runnerId = data['runnerId'] as String?;
        if (reason == 'counterattack') {
          if (runnerId == widget.currentUserId) {
            return (
              key: 'نجحت الهجمة المضادة! اندفع الحارس 5 أمتار للخلف وانفك الاشتباك',
              values: const {},
            );
          }
          if (_snapshot.role == 'guardian' ||
              _guardianUserId == widget.currentUserId) {
            return (
              key: 'أصابك الهارب! تراجعت 5 أمتار للخلف وانفك الاشتباك',
              values: const {},
            );
          }
          if (runnerId != null) {
            return (
              // i18n-key: يُحلّ في موضع العرض
              key: 'فكّ {runner} الاشتباك بهجمة مضادة!',
              values: {'runner': _displayNameFor(runnerId)},
            );
          }
        }
        return (
          // i18n-key: يُحلّ في موضع العرض
          key: 'انتهى الاشتباك',
          values: const {},
        );
      }
      // **سلّم الاقتراب: المعلومة التي كانت ناقصة تماماً.**
      //
      // قبل هذا الإصلاح كان اللاعب الكفيف يسمع خطوات الحارس **قريباً أو بعيداً**
      // فقط (`guardianStepProfile`، حدّه ١٠ أمتار)، ثم يقفز الحكم إلى الاشتباك
      // عند ٣ — **بلا شيء بينهما**. أي أنه لم يكن يعرف أن الخطر يقترب إلا في
      // اللحظة التي صار فيها الاشتباك واقعاً.
      //
      // **والحدث يصل إلى صاحبه وحده** (توجيهه في `eventDataForRecipient`)، فلا
      // حاجة لفحص `eventUserId` هنا — وهذا مقصود: لو بُثّ للجميع لسمع هاربٌ في
      // الطرف الآخر تحذيراً لا يخصّه.
      //
      // **والرقم يُنطق والنبرة تُسمع.** المقطع الصوتي يحمل درجة الإلحاح، والنطق
      // يحمل النطاق (٥ · ٨ · ١٠). ولا تعارض بينهما لأن المقاطع **غير منطوقة**
      // (مقيس: فرش ضجيج · طرقة · نبض دوري) — فلا يقول الصوت رقماً يناقض النطق.
      //
      // **و«أمتار» جمعٌ صحيح لكل النطاقات هنا** (٣–١٠ في العربية تُجمع)، ولهذا
      // لم تُستعمل صيغة `{distance} متر` المجرّدة المتبعة في إعلان الموقع: نطاقات
      // هذا السلّم ٥ و٨ و١٠، وكلها في مدى الجمع.
      case 'guardian_proximity': {
        final kind = data['kind'] as String?;
        final band = (data['band'] as num?)?.toInt();
        if (kind == 'retreat') {
          // **الخروج من السلّم (> ١٠ أمتار) لا رقم له**، فيُعلن الابتعاد بلا
          // نطاق. والنطق بلا رقم هنا أصدق من نطق رقم منقضٍ.
          if (band == null) {
            return (key: 'الحارس يبتعد', values: const {});
          }
          return (
            // i18n-key: يُحلّ في موضع العرض
            key: 'الحارس يبتعد، {distance} أمتار',
            values: {'distance': band},
          );
        }
        if (band == null) return none;
        return (
          // i18n-key: يُحلّ في موضع العرض
          key: 'تحذير: الحارس يقترب، {distance} أمتار',
          values: {'distance': band},
        );
      }
      case 'runner_rescued': {
        final targetUserId = data['targetUserId'] as String?;
        final rescuerId = data['rescuerId'] as String?;
        if (targetUserId == null || targetUserId == widget.currentUserId) {
          return (key: 'تم الإنقاذ، انتقلت إلى المنطقة الآمنة', values: const {});
        }
        if (rescuerId == widget.currentUserId) {
          return (
            // i18n-key: يُحلّ في موضع العرض
            key: 'أنقذت {runner} ونقلته إلى المنطقة الآمنة',
            values: {'runner': _displayNameFor(targetUserId)},
          );
        }
        return (
          // i18n-key: يُحلّ في موضع العرض
          key: 'تم إنقاذ الهارب {runner} إلى المنطقة الآمنة',
          values: {'runner': _displayNameFor(targetUserId)},
        );
      }
      case 'invisibility_activated':
        return _effectEnded(
          eventUserId,
          self: 'تم تفعيل الاختفاء، المدة دقيقة واحدة',
          other: 'اختفى {player} لمدة دقيقة',
        );
      case 'speed_activated':
        return _effectEnded(
          eventUserId,
          self: 'تم تفعيل زيادة السرعة، المدة دقيقتان',
          other: 'فعّل {player} زيادة السرعة لمدة دقيقتين',
        );
      // **حدثان كانا مسموعين في العميل ولا يُصدرهما الخادم قطّ (د١٢).**
      // `invisibility_end.wav` و`speed_end.wav` مربوطان بهذين الاسمين في
      // `_audioController`، وملفّاهما موجودان في `assets/audio/games/dark-island/`
      // — فلا يسمعهما أحد لأن الخادم لا يُصدر الحدثين. والنقص كان من طرف الخادم
      // وحده، والعميل كان ينتظرهما.
      case 'invisibility_expired':
        return _effectEnded(
          eventUserId,
          self: 'انتهى اختفاؤك، عدت مرئياً',
          other: 'انتهى اختفاء {player}',
        );
      case 'speed_expired':
        return _effectEnded(
          eventUserId,
          self: 'انتهت زيادة سرعتك، عادت حركتك عادية',
          other: 'انتهت زيادة سرعة {player}',
        );
      case 'phase_started':
        return (
          key: 'بدأت المرحلة {phase}',
          values: {'phase': (data['phase'] as num?)?.toInt() ?? 1},
        );
      case 'guardian_defeated':
        return (key: 'هُزمت حارسة الظلام', values: const {});
      case 'finalist_qualified': {
        final finalistId = data['finalistId'] as String?;
        if (finalistId == widget.currentUserId) {
          return (
            // i18n-key: يُحلّ في موضع العرض
            key: 'تأهلت إلى المرحلة الخامسة النهائية!',
            values: const {},
          );
        }
        return (
          // i18n-key: يُحلّ في موضع العرض
          key: 'تأهل {player} إلى المرحلة الخامسة النهائية',
          values: {'player': _displayNameFor(finalistId)},
        );
      }
      case 'runner_defeated':
        final runnerId = data['runnerId'] as String?;
        final runnerName = _displayNameFor(runnerId);
        if (data['reason'] == 'plane_crash') {
          if (runnerId == widget.currentUserId) {
            return (
              key: 'لم تنزل من الطائرة في الوقت المحدد! لقد سقطت الطائرة وخسرت المباراة.',
              values: const {},
            );
          }
          return (
            key: 'الهارب {runner} مات بتأخره في الطائرة',
            values: {'runner': runnerName},
          );
        }
        if (runnerId == widget.currentUserId) {
          return (
            key: 'تم إقصاؤك من المباراة، لقد خسرت',
            values: const {},
          );
        }
        return (
          key: 'تم إقصاء الهارب {runner}',
          values: {'runner': runnerName},
        );
      case 'match_won':
        return (key: 'انتهت المباراة، تم إعلان الفائز', values: const {});
      case 'encounter_claimed':
        return (key: 'تم حجز المواجهة', values: const {});
      case 'encounter_released':
        return (
          // i18n-key: يُحلّ في موضع العرض
          key: 'تحرّر حجز المواجهة',
          values: const {},
        );
      case 'attack_available':
        if (_isSpectator || _snapshot.role != 'runner') return none;
        return (
          // i18n-key: يُحلّ في موضع العرض
          key: 'الهجوم متاح الآن',
          values: const {},
        );
      case 'airdrop_spawned':
        return (
          key: 'صندوق إمداد جوي يسقط بالمظلة في المنطقة {region}!',
          values: {'region': _regionName(data['region'] as String?)},
        );
      case 'airdrop_claimed':
        final claimUserId = data['userId'] as String?;
        final claimRole = data['role'] as String?;
        final reward = data['reward'] as String?;
        final rewardText = _rewardText(reward);
        if (claimRole == 'guardian') {
          return (
            key: 'استولى الحارس على صندوق الإمداد وحصل على {reward}!',
            values: {'reward': rewardText},
          );
        }
        return (
          key: 'فتح الهارب {runner} صندوق الإمداد وحصل على {reward}!',
          values: {
            'runner': _displayNameFor(claimUserId),
            'reward': rewardText,
          },
        );
      case 'airdrop_expired':
        return (
          key: 'انتهت صلاحية صندوق الإمداد واختفى',
          values: const {},
        );
      case 'guardian_query_result':
        if (data['hidden'] == true) {
          return (key: 'الحارسة مختفية', values: const {});
        }
        return (
          key: 'الحارسة في المنطقة {region}، {distance} متر',
          values: {
            'region': _regionName(data['region'] as String?),
            'distance': (data['distance'] as num?)?.toInt() ?? 0,
          },
        );
      case 'runners_query_result':
        final runners = (data['runners'] as List? ?? const []).cast<Map>();
        if (runners.isEmpty) return (key: 'لا يوجد هاربون', values: const {});
        // كل هارب جملة كاملة مستقلة: القالب جملة واحدة، والقيمة `{runner}`
        // تحمل الجملة كاملة. ولو جمعتُ المناطق في قالب واحد لانكسر الترتيب
        // في الفرنسية — فالجملة الواحدة وحدها ما يضمن موضعاً سليماً.
        return (
          key: '{runner}',
          values: {
            'runner': runners.map(_runnerSentence).join('. '),
          },
        );
      case 'effect_time_result':
        final milliseconds = (data['remainingMs'] as num?)?.toInt() ?? 0;
        final seconds = (milliseconds / 1000).ceil();
        return (
          key: 'المتبقي {minutes} دقيقة و{seconds} ثانية',
          values: {'minutes': seconds ~/ 60, 'seconds': seconds % 60},
        );
      default:
        return none;
    }
  }

  /// يردّ **مفتاح المعجم** لا النصّ: الترجمة في موضع العرض.
  ///
  /// ودالة بحتة (لا `context`) لأنها تُستدعى من `onError` حيث الحالة تُبنى،
  /// والترجمة تحدث في `_announceKey`/`build` حين يكون السياق متاحاً.
  /// **مفتاح مهلة الهجوم وقيمه — بالثواني المنطوقة لا بكلمة «ثانيتين» صمّاء.**
  ///
  /// القياس قبل الإصلاح: هارب مشتبَك يهجم فيُرفض بـ`one_attack_locked`
  /// **بلا أي حِمل زمني**، فيسمع «انتظر ثانيتين ثم اهجم مجددًا» وهو لا يعرف
  /// كم مضى ولا كم بقي. والأثر على لاعب كفيف أنه يظنّ الاشتباك عطّل هجومه
  /// فيكفّ عن المحاولة — والمهلة هي مخرجه الوحيد في المراحل ١-٣.
  /// فالخادم صار يرسل المدة المتبقية (`retryAfterMs`) وهذه تُنطق:
  /// «انتظر ثانيتين» أو «انتظر ثانية» أو «اهجم الآن» بحسب ما بقي فعلًا.
  ///
  /// **والزمن يُقرَّب إلى أعلى** لأن التقريب لأسفل يقول «اهجم الآن» ولم يبقَ
  /// إلا ٣٠٠ مللي، فيسحب اللاعب ويُرفض ثانيةً — فيتعلّم ألا يثق بالرسالة.
  ///
  /// **ويردّ مفتاحاً وقِيَماً لا نصّاً جاهزاً**، لأن النصّ يُبنى في موضع العرض
  /// حيث يُحلّ معجم اللغة (`_announceKey`). ولو أعاد نصّاً عربياً لظهر بالعربية
  /// للاعب الإنجليزي — وهو العطل الذي يحرسه هذا الملف كلّه.
  (String, Map<String, Object?>) _attackLockText(int? retryAfterMs) {
    if (retryAfterMs == null || retryAfterMs <= 0) {
      // بلا حِمل (خادم أقدم) أو انقضى العدّاد — الجملة العامّة الثابتة.
      return ('انتظر ثانيتين ثم اهجم مجددًا', const {});
    }
    final seconds = (retryAfterMs / 1000).ceil();
    return switch (seconds) {
      1 => ('انتظر ثانية ثم اهجم', const {}),
      2 => ('انتظر ثانيتين ثم اهجم', const {}),
      _ => ('انتظر {seconds} ثوانٍ ثم اهجم', {'seconds': seconds}),
    };
  }

  String _errorText(String key) {
    switch (key) {
      case 'wall_collision':
        return 'حاجز أمامك';
      case 'spectator_cannot_move':
        return 'أنت متفرج ولا تشارك في اللعب';
      case 'friendly_fire_disabled':
        return 'لا يمكنك مهاجمة هارب آخر، يمكنك مهاجمة الحارسة فقط';
      case 'plane_drop_in_progress':
        return 'لا يمكن التحرك أثناء مرحلة الهبوط من الطائرة';
      // **رمزا الإنزال المتبقيان.** وكانا يسقطان على «تعذر تنفيذ العملية»
      // العامّة — أي رسالة فشل بلا سبب في أحرج عشر ثوانٍ في اللعبة. والنقر
      // المزدوج على زرّ النزول **متوقّع** من لاعب لا يرى أن نقرته الأولى
      // نجحت، فيحتاج أن يسمع أنه نزل فعلاً لا أن فشل شيء ما.
      case 'already_jumped':
        return 'سبق أن نزلت من الطائرة؛ انتظر بقية الهاربين';
      case 'plane_drop_inactive':
        return 'انتهت مهلة النزول من الطائرة';
      case 'guardian_engaged':
        return 'لا يمكنك مهاجمة الحارسة الآن، إنها في اشتباك مع هارب';
      case 'engagement_disables_defense':
        return 'وضع الدفاع معطل أثناء الاشتباك';
      // ── رفض الهجوم: **أربعة أسباب، أربع جمل** ─────────────────────────
      //
      // **العطل المقيس:** كانت الأربعة تُترجم إلى جملة واحدة — «تمت إعادة
      // بطاقة الهجوم، الحارسة خارج المدى أو الاتجاه». والقياس يقول إن هذه
      // جملة **لا تصلح لأربع حالات مختلفة**، وثلاثة منها لا علاقة لها بالمدى
      // ولا بالاتجاه إطلاقًا:
      //
      // | ما حدث فعلًا | الرمز | الجملة القديمة | صحيح؟ |
      // |---|---|---|---|
      // | أنت في منطقة أخرى تمامًا | `attack_wrong_region` | «خارج المدى أو الاتجاه» | لا |
      // | اتجاهك معاكس | `attack_wrong_direction` | «خارج المدى أو الاتجاه» | نعم جزئيًا |
      // | تبعد ٤٠ مترًا | `attack_out_of_range` | «خارج المدى أو الاتجاه» | نعم جزئيًا |
      // | انتظر ثانيتين فقط | `one_attack_locked` | «خارج المدى أو الاتجاه» | **لا، كذب** |
      //
      // **والأثر على لاعب كفيف محدَّد:** هو لا يرى موقعًا ولا مؤشرًا ولا حالة
      // زرّ. كل ما يملكه هو الجملة. فإذا سمع «خارج المدى أو الاتجاه» وهو في
      // منطقة أخرى، سيبحث عن مسافة أطول — والعلاج الحقيقي أن **ينتقل إلى
      // المنطقة التالية**. فهو يعالج شيئًا لم يعطله، ويدور في حلقة: يعيد
      // السحب، يسمع الجملة نفسها، لا يعرف ما يصلحه.
      //
      // **و`one_attack_locked` أسوأها** لأنه ليس فشلًا أصلًا بل انتظار: اللاعب
      // هجم بنجاح قبل ثانية، والجملة تقول له إن هدفه خارج المدى — فيظنّ أن
      // هجومه الأول فشل، ويبتعد عن حارسة أصابها فعلًا.
      //
      // **فالحكم هنا صار بحسب السبب لا بحسب الصنف**، وكل جملة تقول **ما يفعله
      // اللاعب الآن** لا ما منعه فقط. وهذا هو المعيار نفسه المتّبع في بقية
      // هذا الجدول (انظر `plane_drop_inactive` · `already_jumped`).
      case 'attack_wrong_region':
        return 'الحارسة في منطقة أخرى — انتقل إلى منطقتها أولًا ثم اهجم';
      case 'attack_wrong_direction':
        return _snapshot.role == 'guardian'
            ? 'التفت نحو الهدف — تحرّك خطوة في اتجاهه ثم اهجم'
            : 'التفت نحوها — تحرّك خطوة في اتجاهها ثم اهجم';
      case 'attack_out_of_range':
        return _snapshot.role == 'guardian'
            ? 'الهدف بعيد عنك — اقترب حتى عشرة أمتار ثم اهجم'
            : 'الحارسة بعيدة عنك — اقترب حتى عشرة أمتار ثم اهجم';
      case 'one_attack_locked':
        return 'انتظر ثانيتين ثم اهجم مجددًا';
      case 'game_not_ready':
        return 'اللعبة غير جاهزة، يجب وجود حارس وهارب حي';
      case 'game_not_started':
        return 'لم تبدأ اللعبة بعد؛ انتظر اختيار الحارس من مالك الغرفة';
      case 'owner_required':
        return 'بدء اللعبة متاح لمالك الغرفة فقط';
      case 'invalid_start_setup':
        return 'اختيارات بدء اللعبة غير صالحة؛ راجع اللاعبين والمتفرجين';
      case 'dark_island_auth_required':
        return 'يجب تسجيل الدخول للاتصال باللعبة';
      case 'player_eliminated':
        return 'تم إقصاؤك ولا يمكنك تنفيذ هذا الفعل';
      // **رمزٌ أُضيف مع أوامر الإشراف (`remove_player` · `set_spectator`).**
      // كان يُرسَل من الخادم بلا نصّ فيسقط على «تعذر تنفيذ العملية» — جملة
      // تقول «فشل شيء» ولا تقول **أيّ شيء**. وهو لا يقع إلا على رسالة ناقصة
      // المعرّف، فاللاعب لا ذنب له فيه ولا فعل يصلحه؛ ولذلك تقول الجملة إن
      // الطلب لم يُفهم ولم يُنفَّذ، لا إن خطأً وقع منه.
      case 'invalid_player':
        return 'لم يُحدَّد لاعب صالح لهذا الطلب؛ أعد المحاولة';
      case 'match_finished':
        return 'انتهت المباراة';
      // **ورفضٌ بسبب مسموع لا صمت.** الإيماءة أثناء الإيقاف المؤقت تُرفض على
      // الخادم، فلو سقط الرمز على «تعذر تنفيذ العملية» لظنّ اللاعب التطبيق
      // معطوباً وأعاد الإيماءة — والسبب الحقيقي أن المالك أوقف المباراة.
      case 'match_paused':
        return 'المباراة موقوفة مؤقتاً؛ انتظر استئناف مالك الغرفة';
      case 'identity_mismatch':
        return 'تعذر التحقق من هوية الاتصال';
      case 'duplicate_join':
        return 'هذا الحساب متصل بالفعل';
      case 'role_locked':
        return 'تم تثبيت دورك ولا يمكن تغييره الآن';
      case 'game_already_started':
        return 'بدأت اللعبة ولا يمكن إضافة لاعب جديد';
      case 'invalid_effect':
        return 'نوع التأثير غير صالح';
      case 'self_rescue_rejected':
        return 'لا يمكنك إنقاذ نفسك';
      case 'rescue_unavailable':
      case 'rescue_out_of_range':
      case 'no_rescue_target':
        return 'لا يوجد هارب مشتَبك يحتاج إلى الإنقاذ';
      case 'airdrop_already_claimed':
        return 'سبقك لاعب آخر واستولى على محتوى الإمداد';
      case 'no_active_airdrop':
        return 'لا يوجد صندوق إمداد متاح حالياً';
      case 'airdrop_out_of_range':
        return 'أنت بعيد عن صندوق الإمداد';
      case 'spectator_cannot_claim':
        return 'المتفرج لا يمكنه فتح الإمداد';
      case 'connection_error':
      case 'connection_restore_required':
        return 'الاتصال غير مستقر';
      // **رموز كانت تنهار كلها إلى «تعذر تنفيذ العملية».** والرسالة العامّة
      // أسوأ من الصمت في تطبيق موجَّه لقارئ الشاشة: اللاعب يسمع أن شيئاً فشل
      // ولا يعرف **أيّ شيء** ولا **هل يُعيد**. والرمز الذي لا نصّ له يُعلَن
      // فشلاً بلا سبب، فيُكرّر الفعل نفسه أو يتوقّف عن اللعب.
      //
      // **ولا تُكرَّر المفاتيح حيث تتّفق الحالات:** `card_not_available` يعود
      // إلى نصّ `out_of_cards` نفسه لأن المعنى واحد من جهة اللاعب (لا بطاقة
      // متاحة)، واختلاف المصدر شأن داخلي لا يُسمع.
      case 'card_not_available':
      case 'out_of_cards':
        return 'لا توجد بطاقة متاحة';
      case 'unknown_card':
        return 'بطاقة غير معروفة';
      case 'invalid_move':
        return 'حركة غير صالحة';
      case 'invalid_distance':
        return 'مسافة الحركة غير صالحة';
      case 'not_allowed':
        return 'هذا الفعل غير متاح لك الآن';
      case 'duplicate_request':
        return 'تم تجاهل الطلب المكرر';
      case 'encounter_claimed':
        return 'المواجهة محجوزة لهارب آخر';
      case 'encounter_conditions_failed':
        return 'شروط حجز المواجهة غير مكتملة';
      case 'encounter_not_available':
        return 'لا يمكن حجز المواجهة الآن';
      case 'guardian_unavailable':
        return 'الحارسة غير متاحة الآن';
      case 'no_attack_target':
        return 'لا يوجد هدف للهجوم';
      case 'invalid_json':
        return 'رسالة غير صالحة من التطبيق';
      case 'unknown_message':
        return 'رسالة غير معروفة من التطبيق';
      // **والرمز الوحيد الذي كان يُرسل نصّاً خاماً مكان مفتاحه.** فلم يكن له
      // نصّ يُطلب، وكان يصل إلى اللوحة برسالة جافاسكربت إنجليزية لا تُترجم
      // فيقع على «تعذر تنفيذ العملية». وصار الخادم يُرسل المفتاح المستقرّ
      // ويُبقي التفصيل في سجلّه — فصار لهذا الفرع ما يناديه.
      case 'internal_error':
        return 'تعذر تنفيذ الطلب بسبب خطأ داخلي؛ أعد المحاولة';
      case 'maximum_players_reached':
        return 'اكتمل الحد الأقصى للاعبين في هذه المباراة';
      case 'no_available_bot':
        return 'لا يوجد بوت متاح للاستبدال الآن';
      case 'replacement_not_eligible':
        return 'لا يمكن تنفيذ الاستبدال لهذا اللاعب الآن';
      case 'match_in_progress':
        return 'المباراة قيد التشغيل بالفعل';
      case 'cannot_add_bot_during_match':
        return 'لا يمكن إضافة بوت أثناء المباراة الجارية';
      case 'cannot_remove_bot_during_match':
        return 'لا يمكن إزالة بوت أثناء المباراة الجارية';
      case 'bot_not_found':
        return 'لم يتم العثور على البوت المطلوب';
      case 'bot_not_banned':
        return 'هذا البوت غير محظور في هذه الغرفة';
      case 'room_full':
        return 'الغرفة ممتلئة ولا يمكن إضافة المزيد';
      case 'invalid_join':
        return 'تعذر الانضمام إلى المباراة ببيانات غير صالحة';
      case 'effect_already_active':
        return 'هذا التأثير مفعل لديك بالفعل';
      case 'not_joined':
        return 'يجب الانضمام إلى الغرفة أولاً';
      case 'invalid_server_message':
        return 'رسالة غير صالحة من الخادم';
      case 'unknown_error':
      default:
        return 'تعذر تنفيذ العملية';
    }
  }

  /// **إعلان تعليمات الإنزال لمن لم يسمعها.** وهو المسار الوحيد الذي يغطّي
  /// إعادة الاتصال والفتح المتأخّر، لأن حدث `started` لا يُعاد إرساله.
  ///
  /// **ولا يُعلن مرّتين:** `_planeDropBriefed` يضبطه مسار الحدث أيضاً، فاللاعب
  /// الذي وصلته التعليمات وقت البدء لا يسمعها ثانيةً عند أول لقطة. ويُصفَّر
  /// عند خروجنا من حالة الإنزال، فمباراة تالية لها تعليماتها.
  void _briefPlaneDropIfMissed(DarkIslandSnapshot snapshot) {
    final inDrop = snapshot.started && snapshot.planeDrop?.active == true;
    if (!inDrop) {
      _planeDropBriefed = false;
      _planeDropCountdownAnnounced.clear();
      return;
    }
    if (_isSpectator || _planeDropBriefed) return;
    if (snapshot.role == 'runner') {
      _planeDropBriefed = true;
      _announceKey('لقد وصلت إلى الجزيرة، يرجى النزول من الطائرة خلال {seconds} ثوانٍ', {
        'seconds': darkIslandPlaneDropSecondsLeft(
          endsAt: snapshot.planeDrop?.endsAt,
          nowMs: DateTime.now().millisecondsSinceEpoch,
        ),
      });
      return;
    }
    if (snapshot.role == 'guardian') {
      _planeDropBriefed = true;
      _announceKey('أنت حارس الجزيرة، بانتظار هبوط الهاربين على الجزيرة...');
    }
  }

  /// **عدّاد العشر ثوانٍ.** والمهلة قاتلة (`plane_crash` في `_alarm`)، فالصمت
  /// فيها ليس هدوءاً بل إسقاط للاعب لا يعرف كم بقي له.
  ///
  /// **ولماذا نبضة كل ثانية وقرارُ الإعلان في دالة نقيّة؟** لأن المؤقّت يقيس
  /// الزمن و`shouldAnnounceDarkIslandPlaneDropCountdown` تقرّر — فيُقاس القرار
  /// باختبار بلا انتظار ثوانٍ حقيقية.
  ///
  /// **والعدّاد للهارب وحده.** فالحارس مجمَّد أيضاً لكنه بلا مهلة: لا فعل
  /// مطلوب منه، ولا موت إن انتظر. فإعلان رقم له صوت بلا فعل يتبعه.
  void _syncPlaneDropCountdown(DarkIslandSnapshot snapshot) {
    final mustJump = !_isSpectator &&
        snapshot.started &&
        !snapshot.paused &&
        snapshot.planeDrop?.active == true &&
        snapshot.role == 'runner' &&
        snapshot.planeDrop?.jumped != true;
    if (!mustJump) {
      _planeDropTicker?.cancel();
      _planeDropTicker = null;
      return;
    }
    if (_planeDropTicker != null) return;
    _planeDropTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final endsAt = _snapshot.planeDrop?.endsAt;
      final secondsLeft = darkIslandPlaneDropSecondsLeft(
        endsAt: endsAt,
        nowMs: DateTime.now().millisecondsSinceEpoch,
      );
      if (!shouldAnnounceDarkIslandPlaneDropCountdown(secondsLeft)) return;
      if (!_planeDropCountdownAnnounced.add(secondsLeft)) return;
      final secCue = DarkIslandVoicePack.numberCue(secondsLeft);
      _announceKey(
        'متبقٍ {seconds} ثانية للنزول من الطائرة',
        {'seconds': secondsLeft},
        AnnouncePriority.normal,
        secCue != null ? <String>[secCue, 'unit_jump_seconds_left'] : null,
      );
    });
  }

  void _announceSnapshot(DarkIslandSnapshot snapshot) {
    final member = widget.room.members
        .where((item) => item.userId == widget.currentUserId)
        .firstOrNull;
    if (member?.isListener == true ||
        !snapshot.started ||
        snapshot.role == 'spectator' ||
        snapshot.role == 'pending') {
      return;
    }
    if (_positionAnnouncedByEvent) {
      // **والحدث لا يُلغي البصمة، بل يُثبتها.** فإعلان الحدث يحمل الموقع نفسه،
      // ولو لم نُسجّله لظنّت اللقطة التالية أن الموقع «جديد» فأعلنته ثانيةً —
      // أي أن الإصلاح كان سيُنقض من داخل الحارس نفسه.
      _positionAnnouncedByEvent = false;
      _lastAnnouncedPosition = darkIslandPositionSignature(
        region: snapshot.region,
        distance: snapshot.distance,
      );
      return;
    }
    if (snapshot.region == null || snapshot.distance == null) return;
    if (snapshot.airdrop?.active == true &&
        snapshot.region == snapshot.airdrop?.region) {
      final airdropGap =
          (snapshot.distance! - snapshot.airdrop!.distance).abs();
      if (airdropGap <= 10 && airdropGap != _lastBeaconGap) {
        final volume = (1.0 - (airdropGap / 12.0)).clamp(0.25, 1.0);
        unawaited(_audioController.playAirdropBeacon(volume: volume));
      }
      _lastBeaconGap = airdropGap;
    } else {
      _lastBeaconGap = null;
    }
    final position = darkIslandPositionSignature(
      region: snapshot.region,
      distance: snapshot.distance,
    );
    // **القرار هنا، وتنفيذه أدناه — والشرط واحد في موضع واحد.**
    if (!shouldAnnounceDarkIslandPosition(
      current: position,
      last: _lastAnnouncedPosition,
    )) {
      return;
    }
    _lastAnnouncedPosition = position;
    _announceKey('المنطقة {region}، {distance} متر', {
      'region': _regionName(snapshot.region),
      'distance': snapshot.distance,
    }, AnnouncePriority.normal, DarkIslandVoicePack.positionCues(snapshot.region, snapshot.distance));
  }

  String _displayNameFor(String? userId) {
    if (userId == null || userId.isEmpty) return '';
    final member = widget.room.members
        .where((m) => m.userId == userId)
        .firstOrNull;
    if (member != null && member.displayName.isNotEmpty) {
      return member.displayName;
    }
    final bot = _snapshot.bots
        .where(
          (b) =>
              (b['id'] as String?) == userId ||
              (b['userId'] as String?) == userId,
        )
        .firstOrNull;
    if (bot != null && (bot['displayName'] as String?)?.isNotEmpty == true) {
      return bot['displayName'] as String;
    }
    return userId;
  }

  /// يبني جملة هارب واحدة: الاسم والمنطقة والمسافة في قالب مترجم.
  ///
  /// تُترجم هنا **في موضع العرض** لأن هذه الجملة لا تُخزَّن، بل تُبنى لحظة
  /// الإعلان — و`context` متاح. ولو أُعيدت عربية لأُعلنت عربيةً لمن لا يقرؤها.
  String _runnerSentence(Map runner) {
    return AppStrings.of(context).text('{runner} في المنطقة {region}، {distance} متر', {
      'runner': _displayNameFor(runner['userId'] as String?),
      'region': _regionName(runner['region'] as String?),
      'distance': (runner['distance'] as num?)?.toInt() ?? 0,
    });
  }

  /// صياغة انتهاء تأثير زمني: **مخاطبةٌ لصاحبه، وتسميةٌ لغيره** (د١٢).
  ///
  /// ولماذا لا تُترك الجملة عامّة كما في `speed_activated`/`invisibility_activated`؟
  /// لأن الحدث هناك **تأكيدٌ لمن ضغط البطاقة** فيكفيه ألّا يُسمّى، وهنا **خبرٌ عن
  /// غيره** في لعبة فيها خمسة لاعبين: و«انتهى الاختفاء» بلا اسم لا يقول لمن سمعه
  /// عمّن يتحدّث، وعليه يُبنى قرار (الحارس يطارد من عاد مرئياً). والفارق بين
  /// الموضعين هو **موضع المعلومة في الجملة**، لا تفضيل أسلوبي.
  ({String key, Map<String, Object?> values}) _effectEnded(
    String? userId, {
    required String self,
    required String other,
  }) {
    if (userId == null || userId == widget.currentUserId) {
      return (key: self, values: const {});
    }
    return (key: other, values: {'player': _displayNameFor(userId)});
  }

  /// أولوية النطق للحدث: تحذيرات القتال والاشتباك والحسم تقاطع التراكم القديم.
  AnnouncePriority _priorityForEvent(DarkIslandEvent event) => switch (event.name) {
    'engagement_started' ||
    'runner_struck' ||
    'runner_struck_by_guardian' ||
    'runner_defeated' ||
    'guardian_defeated' ||
    'finalist_qualified' ||
    'match_won' => AnnouncePriority.critical,
    'guardian_proximity' =>
      event.data['kind'] == 'approach' && (event.data['band'] as num?)?.toInt() == 5
          ? AnnouncePriority.critical
          : AnnouncePriority.normal,
    _ => AnnouncePriority.normal,
  };

  /// يُعلن **بمفتاح المعجم** لا بنصّ جاهز: الترجمة تحدث هنا، حيث `context`
  /// متاح، لا حيث يُبنى المفتاح (وهو موضع لا يملك سياقاً).
  ///
  /// وعند إيقاف قارئ الشاشة يجرّب مقاطع ElevenLabs الصوتية أولاً ثم يسقط إلى
  /// القناة النصية الاحتياطية بسلاسة إن لم تتوافر الحزمة.
  void _announceKey(
    String key, [
    Map<String, Object?> values = const {},
    AnnouncePriority priority = AnnouncePriority.normal,
    List<String>? voiceCues,
  ]) {
    if (key.isEmpty) return;
    final cues = voiceCues ?? DarkIslandVoicePack.cuesForStaticKey(key);
    _announceCuesWithText(
      cues,
      fallbackText: AppStrings.of(context).text(key, values),
      priority: priority,
    );
  }

  void _announceCuesWithText(
    List<String>? cues, {
    required String fallbackText,
    AnnouncePriority priority = AnnouncePriority.normal,
  }) {
    if (fallbackText.trim().isEmpty) return;
    if (!SemanticsBinding.instance.semanticsEnabled &&
        ref.read(settingsControllerProvider).spokenGameAnnouncements &&
        cues != null &&
        cues.isNotEmpty) {
      final lang = Localizations.localeOf(context).languageCode;
      unawaited(
        _speakVoiceOrFallback(
          cues,
          languageCode: lang,
          fallbackText: fallbackText,
          priority: priority,
        ),
      );
      return;
    }
    _announce(fallbackText, priority: priority);
  }

  Future<void> _speakVoiceOrFallback(
    List<String> cues, {
    required String languageCode,
    required String fallbackText,
    required AnnouncePriority priority,
  }) async {
    final played = await _audioController.speakVoiceCues(
      cues,
      languageCode: languageCode,
      interrupt: priority == AnnouncePriority.critical,
    );
    if (played || !mounted) return;
    _announce(fallbackText, priority: priority);
  }

  void _announce(
    String text, {
    AnnouncePriority priority = AnnouncePriority.normal,
  }) {
    unawaited(_audioController.duckForAnnouncement());
    ref.read(gameAnnouncerProvider).announce(text, priority: priority);
  }

  void _runQuery(VoidCallback action) {
    unawaited(_audioController.onQuery());
    action();
  }

  /// اسم المنطقة بلغة اللاعب.
  ///
  /// وليست `_regionArabic` بعد اليوم: القيمة تُترجم في موضع العرض، فالقائمة
  /// العربية هنا **مفاتيح معجم** لا نصّ معروض، و`{region}` يحمل الناتج المترجم.
  String _regionName(String? region) {
    final strings = AppStrings.of(context);
    switch (region) {
      case 'north':
        return strings.text('الشمالية');
      case 'south':
        return strings.text('الجنوبية');
      case 'east':
        return strings.text('الشرقية');
      case 'west':
        return strings.text('الغربية');
      case 'center':
        return strings.text('الوسطى');
      default:
        return strings.text('غير معروفة');
    }
  }

  String _rewardText(String? reward) {
    final strings = AppStrings.of(context);
    switch (reward) {
      case 'attack':
        return strings.text('بطاقة هجوم إضافية');
      case 'speed':
        return strings.text('بطاقة سرعة مضاعفة');
      case 'invisibility':
        return strings.text('بطاقة اختفاء نادرة');
      case 'health':
        return strings.text('حقيبة إسعاف وشفاء');
      default:
        return strings.text('عتاد إضافي');
    }
  }

  @override
  Widget build(BuildContext context) {
    // **القرار يُقرأ من `_isSpectator` ولا يُعاد اشتقاقه هنا.**
    // صار للمتفرّج موضعان يقرؤانه (إخفاء اللوحة، وصوت نتيجة المباراة)، فاشتقاقه
    // مرّتين يجعل شرطاً يُصلَح في أحدهما ويُنسى في الآخر — وهو صنف العطل نفسه
    // (ع٣): حالة تُكتب ولا يُجدَّل لها من ينفّذها.
    final isSpectator = _isSpectator;
    // **إخفاء اللوحة كلها لا تجميدها.** كانت تُخفى قبل البدء فقط، فتبقى كاملة
    // — سطح اللعب وأزرار الاستعلام — بعد إعلان الفائز، فكل لمسة تُرسل إلى
    // الخادم فيردّ `match_finished` ويُسمع جرس الإنذار. والآن تُخفى عند
    // الانتهاء وعند الإيقاف المؤقت وعند الإيقاف: تبقى الغرفة وحدها.
    if (!shouldShowDarkIslandPanel(
      isSpectator: isSpectator,
      gameStatus: _client.gameStatus,
    )) {
      return const SizedBox.shrink();
    }

    final strings = AppStrings.of(context);
    // الوضع يُخزَّن مفتاحاً ويُترجم عند العرض (`{mode}`)، فلا يتجمّد على لغة.
    final currentMode = _mode == 'attack'
        ? strings.text('الهجوم')
        : strings.text('الدفاع');
    // **والإيقاف المؤقت يُطفئ أوامر اللعب.** والخادم يرفضها أيضاً (بوّابة واحدة
    // في `_handleMessage`)، وهذا حارسٌ ثانٍ لأن **السطح نفسه** يجب أن يتوقّف:
    // لاعب يسمع «المباراة موقوفة مؤقتاً» ثم يسحب فيُقال له «لا يمكنك التحرك»
    // هو لاعب يظنّ التطبيق متناقضاً. فالوجهان معاً: لا أمر يُرسَل، ولا أمر
    // يُقبل — ولا يظهر سطح الإيماءات ولا أزرار الاستعلام أصلاً.
    final canPlay = !_snapshot.paused &&
        (_snapshot.role == 'runner' || _snapshot.role == 'guardian') &&
        (_snapshot.role != 'runner' || (_snapshot.runnerHealth == null || _snapshot.runnerHealth! > 0));
    final botsJoined = _snapshot.bots
        .map((bot) => bot['displayName'])
        .join(strings.text('، '));

    return CallbackShortcuts(
      bindings: canPlay && _snapshot.planeDrop?.active == true &&
              _snapshot.role == 'runner' &&
              _snapshot.planeDrop?.jumped != true
          ? <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.keyJ): () =>
                  _client.jumpFromPlane(),
              const SingleActivator(LogicalKeyboardKey.keyS): () =>
                  _client.jumpFromPlane(),
            }
          : canPlay && _snapshot.planeDrop?.active != true
              ? <ShortcutActivator, VoidCallback>{
                  const SingleActivator(LogicalKeyboardKey.keyW): () =>
                      _handleGesture('up', 1),
                  const SingleActivator(LogicalKeyboardKey.keyS): () =>
                      _handleGesture('down', 1),
                  const SingleActivator(LogicalKeyboardKey.keyA): () =>
                      _handleGesture('left', 1),
                  const SingleActivator(LogicalKeyboardKey.keyD): () =>
                      _handleGesture('right', 1),
                  const SingleActivator(LogicalKeyboardKey.keyT): _turnInPlace,
                  const SingleActivator(LogicalKeyboardKey.keyQ): () =>
                      _handleTwoFingerGesture('up'),
                  const SingleActivator(LogicalKeyboardKey.keyE): () =>
                      _handleTwoFingerGesture('down'),
                  const SingleActivator(LogicalKeyboardKey.keyC): () =>
                      _handleTwoFingerGesture('right'),
                  const SingleActivator(LogicalKeyboardKey.keyI):
                      _announceStatusSummary,
                  const SingleActivator(LogicalKeyboardKey.keyH):
                      _announceAllGestureHelp,
                  const SingleActivator(LogicalKeyboardKey.keyF): () {
                    if (_canClaimAirdropNear(_snapshot)) {
                      _client.claimAirdrop();
                    } else {
                      _announceStatusSummary();
                    }
                  },
                }
              : const <ShortcutActivator, VoidCallback>{},
      child: Focus(
        autofocus: true,
        child: Semantics(
        container: true,
        label: strings.text(
          'جزيرة الظلام، المرحلة {phase}',
          {'phase': _snapshot.phase},
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            Text(
              strings.text('جزيرة الظلام'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            // **⛔ ولا عنوان «حالة الاتصال» في اللوحة (ع١٧).** كان هنا عنوان
            // `liveRegion` يقول «حالة الاتصال: متصل» ويُسمعه عند كل تغيّر —
            // وهو أشدّ ضجيجاً من الإعلان المفرد، لأنه يتغيّر **ثلاث مرات** في
            // أول ثانيتين: «جارٍ الاتصال» ← «متصل». فالمباراة تبدأ واللاعب
            // يسمع عن الاتصال لا عن اللعبة. **والاتصال شأن المنصّة** كما قال
            // اللاعب، ولها موضعها الذي تُخبر فيه.
            if (_lastError != null) ...[
              const SizedBox(height: 8),
              Semantics(
                container: true,
                // الخطأ يُترجم **من مفتاحه**: `_errorText` يردّ مفتاح المعجم،
                // و`_lastError` رمز داخلي لا يُعرض.
                label: strings.text('خطأ: {error}', {
                  'error': strings.text(_errorText(_lastError!)),
                }),
                child: ExcludeSemantics(
                  child: Text(
                    strings.text('خطأ: {error}', {
                      'error': strings.text(_errorText(_lastError!)),
                    }),
                  ),
                ),
              ),
            ],
            const Divider(),
            if (_snapshot.started && _snapshot.planeDrop?.active == true) ...[
              if (_snapshot.role == 'runner' && _snapshot.planeDrop?.jumped != true)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Semantics(
                    container: true,
                    button: true,
                    label: strings.text('نزول من الطائرة'),
                    hint: strings.text('اضغط مرتين للنزول من الطائرة الآن'),
                    onTap: () => _client.jumpFromPlane(),
                    child: ExcludeSemantics(
                      child: SizedBox(
                        width: double.infinity,
                        height: 180,
                        child: ExpandedGestureSurface(
                          onGesture: (gesture, _) {
                            if (gesture == 'down') _client.jumpFromPlane();
                          },
                          onDoubleTap: () => _client.jumpFromPlane(),
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF9A3412), Color(0xFF431407)],
                              ),
                              border: Border.all(
                                color: Colors.orangeAccent.withValues(alpha: 0.7),
                                width: 1.8,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.flight_land,
                                  size: 44,
                                  color: Colors.white,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  strings.text('نزول من الطائرة'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  strings.text(
                                    'اسحب للأسفل أو انقر مرتين للنزول من الطائرة',
                                  ),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.white.withValues(alpha: 0.85),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              else if (_snapshot.role == 'runner' && _snapshot.planeDrop?.jumped == true)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24.0),
                  child: Semantics(
                    container: true,
                    label: strings.text('تم الهبوط بنجاح! بانتظار اكتمال هبوط باقي الهاربين...'),
                    child: ExcludeSemantics(
                      child: Text(
                        strings.text('تم الهبوط بنجاح! بانتظار اكتمال هبوط باقي الهاربين...'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                )
              else if (_snapshot.role == 'guardian')
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24.0),
                  child: Semantics(
                    container: true,
                    label: strings.text('أنت حارس الجزيرة، بانتظار هبوط الهاربين على الجزيرة...'),
                    child: ExcludeSemantics(
                      child: Text(
                        strings.text('أنت حارس الجزيرة، بانتظار هبوط الهاربين على الجزيرة...'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24.0),
                  child: Semantics(
                    container: true,
                    label: strings.text('مرحلة الإنزال الجوي: الهاربون يهبطون من الطائرة...'),
                    child: ExcludeSemantics(
                      child: Text(
                        strings.text('مرحلة الإنزال الجوي: الهاربون يهبطون من الطائرة...'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                ),
            ] else ...[
              if (_snapshot.paused)
                Semantics(
                  container: true,
                  label: strings.text('تم إيقاف اللعبة مؤقتاً من قبل المالك'),
                  child: ExcludeSemantics(
                    child: Text(
                      strings.text('تم إيقاف اللعبة مؤقتاً من قبل المالك'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
              if (!canPlay && !_snapshot.paused)
                Semantics(
                  container: true,
                  label: _snapshot.role == 'spectator'
                      ? strings.text('أنت متفرج ولا تشارك في اللعب')
                      : strings.text('بانتظار بدء المباراة واختيار الحارس من مالك الغرفة'),
                  child: ExcludeSemantics(
                    child: Text(
                      _snapshot.role == 'spectator'
                          ? strings.text('أنت متفرج ولا تشارك في اللعب')
                          : strings.text('بانتظار بدء المباراة واختيار الحارس من مالك الغرفة'),
                    ),
                  ),
                ),
              if (!canPlay && !_snapshot.paused && _snapshot.bots.isNotEmpty)
                Semantics(
                  container: true,
                  label: strings.text('البوتات المضافة: {bots}', {'bots': botsJoined}),
                  child: ExcludeSemantics(
                    child: Text(
                      strings.text('البوتات المضافة: {bots}', {'bots': botsJoined}),
                    ),
                  ),
                ),
              if (canPlay)
                Semantics(
                  container: true,
                  header: true,
                  label: strings.text('المرحلة {phase} — الوضع: {mode}', {
                    'phase': _snapshot.phase,
                    'mode': currentMode,
                  }),
                  child: ExcludeSemantics(
                    child: Text(
                      strings.text('المرحلة {phase} — الوضع: {mode}', {
                        'phase': _snapshot.phase,
                        'mode': currentMode,
                      }),
                    ),
                  ),
                ),
              if (canPlay)
                _DarkIslandAtmosphericHud(
                  snapshot: _snapshot,
                  mode: _mode,
                  strings: strings,
                ),
              const SizedBox(height: 12),
              if (canPlay && _snapshot.airdrop?.active == true) ...[
                if (_canClaimAirdropNear(_snapshot))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Semantics(
                      container: true,
                      label: strings.text('صندوق الإمداد أمامك! اضغط مطولاً لفك القفل'),
                      child: ExcludeSemantics(
                        child: Text(
                          strings.text('صندوق الإمداد أمامك! اضغط مطولاً لفك القفل'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: context.gp.warning,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  )
                else if (_snapshot.region == _snapshot.airdrop!.region &&
                    _snapshot.distance != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Semantics(
                      container: true,
                      label: strings.text(
                        'صندوق الإمداد على بعد {distance} متراً',
                        {'distance': (_snapshot.distance! - _snapshot.airdrop!.distance).abs()},
                      ),
                      child: ExcludeSemantics(
                        child: Text(
                          strings.text(
                            'صندوق الإمداد على بعد {distance} متراً',
                            {'distance': (_snapshot.distance! - _snapshot.airdrop!.distance).abs()},
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: context.gp.warning,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
              // ── سطح اللعب الكامل بالإيماءات: بلا أزرار متناثرة ─────────────
              // سطح موحّد يجمع السحب بإصبع، السحب بإصبعين للاستعلامات وعكس
              // الاتجاه، النقر المزدوج لحالة المباراة، والضغط المطوّل للإمداد؛
              // مع إجراءات قارئ الشاشة المخصّصة (CustomSemanticsActions) على
              // العقدة نفسها لمن يشغّل TalkBack.
              if (canPlay)
                Semantics(
                  container: true,
                  label: strings.text('سطح اللعب الكامل بالإيماءات'),
                  value: strings.text('المرحلة {phase} — الوضع: {mode}', {
                    'phase': _snapshot.phase,
                    'mode': currentMode,
                  }),
                  hint: strings.text(
                    'اسحب بإصبع للعب، وبإصبعين للاستعلام وعكس الاتجاه، وانقر مرتين أو اضغط مطولاً للتنفيذ.',
                  ),
                  onTap: _announceStatusSummary,
                  onLongPress: _canClaimAirdropNear(_snapshot)
                      ? () => _client.claimAirdrop()
                      : _announceAllGestureHelp,
                  customSemanticsActions: _buildCustomSemanticsActions(strings),
                  child: ExcludeSemantics(
                    child: SizedBox(
                      height: 280,
                      child: ExpandedGestureSurface(
                        onGesture: _handleGesture,
                        onDoubleTap: _handleDoubleTap,
                        onLongPressStart: _canClaimAirdropNear(_snapshot)
                            ? _startAirdropUnlock
                            : _announceAllGestureHelp,
                        onLongPressEnd: () => _cancelAirdropUnlock(),
                        onLongPressCancel: () => _cancelAirdropUnlock(),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: (_isUnlockingAirdrop
                                      ? context.gp.warning
                                      : (_mode == 'attack'
                                          ? const Color(0xFFEF4444)
                                          : const Color(0xFF38BDF8)))
                                  .withValues(alpha: 0.7),
                              width: 1.8,
                            ),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: _mode == 'attack'
                                  ? const [Color(0xFF2B1014), Color(0xFF130B0F)]
                                  : const [Color(0xFF0E1F2E), Color(0xFF0B131D)],
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _isUnlockingAirdrop
                                    ? Icons.lock_open_rounded
                                    : (_mode == 'attack'
                                        ? Icons.flash_on_rounded
                                        : Icons.touch_app_rounded),
                                size: 40,
                                color: _isUnlockingAirdrop
                                    ? context.gp.warning
                                    : (_mode == 'attack'
                                        ? const Color(0xFFFCA5A5)
                                        : const Color(0xFF7DD3FC)),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _isUnlockingAirdrop
                                    ? strings.text('جارٍ فك القفل... {percent}%', {
                                        'percent': (_airdropUnlockProgress * 100).round(),
                                      })
                                    : strings.text('سطح اللعب الكامل بالإيماءات'),
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              if (_isUnlockingAirdrop) ...[
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: _airdropUnlockProgress,
                                    minHeight: 8,
                                    color: context.gp.warning,
                                    backgroundColor: Colors.white12,
                                  ),
                                ),
                              ] else ...[
                                const SizedBox(height: 10),
                                Text(
                                  strings.text('إصبع واحد: الحركة والبطاقات والوضع'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  strings.text('إصبعان: رادار · رفاق · عكس اتجاه · حجز/تأثير'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.72),
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  strings.text('نقر مرتين: قراءة الحالة · ضغط مطول: الإمداد أو الدليل'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.65),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
            // **ولا نطق لـ«جارٍ الاتصال» (ع١٧).** المؤشّر المرئي يبقى لمن ينظر،
            // لكنه بلا `Semantics` وبلا `liveRegion`: فمن لا يرى لا يحتاج كلمة
            // عن اتصالٍ هو شأن المنصّة، ووجودها هنا يُسمعه ضجيجاً في اللحظة
            // التي ينتظر فيها أن يسمع عن **اللعبة**.
            if (_connecting) const LinearProgressIndicator(),
          ],
          ),
        ),
      ),
    ),
    );
  }
}

/// **زرّ فعل واحد بعقدة دلالة واحدة** — متاح للمنصّة والاختبارات المستقلة.
///
/// **ولماذا وِدجة عامّة لا دالّة خاصة؟** لأن وضع الأزرار يحتاج الزرّ نفسه في
/// موضعين، والدلالة هنا **إصلاحٌ مقيس** لا شكل تجميلي: كان الوسم بلا `container`
/// فيُنشئ عقدةً **أباً** للزرّ الذي يُنشئ عقدته، فيجد اللاعب **موقفَي تركيز
/// لزرّ واحد**. (قِيس بـ`SemanticsOwner` على الشكلين: مع `onTap` بلا `container`
/// ⇒ **عقدتان** بفعل نقر؛ وبـ`container` + `ExcludeSemantics` ⇒ **عقدة واحدة**
/// تحمل الوسم والتلميح والفعل معاً.)
///
/// **ولماذا لا يكفي حذف `onTap:` وحده؟** لأنه يُنتج الأسوأ: العقدة الأب تبقى
/// **موسومة وبلا فعل**، فيسمع اللاعب الاسم ثم لا يحدث شيء عند النقر، ثم يمرّ
/// إلى عقدة الزرّ تحته فيسمع الاسم مرّة ثانية. فالحلّ **عقدة واحدة، لا عقدتان
/// أنقص**.
