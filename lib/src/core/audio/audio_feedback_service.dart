import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../async/serial_operation_queue.dart';
import '../network/internal_asset_store.dart';
import 'system_audio_service.dart';

enum AppSound {
  loginSuccess,
  doorKnock,
  doorOpen,
  microphoneOpened,
  microphoneClosed,
  roomMadePublic,
  roomMadePrivate,
  connectionLost,
  connectionRestored,
  maintenanceStarted,
  roomMemberJoined,
  roomMemberLeft,
  roomMemberKicked,
  roomMemberBanned,
  roomOwnerAssigned,
  gameManagerAssigned,
  spectatorModeEnabled,
  friendRequestSent,
  friendEnteredGamePlanet,
  friendLeftGamePlanet,
  inviteSent,
  inviteReceived,
  messageSent,
  messageReceived,
  moderationChanged,
  gameStarted,
  gameStopped,
  gameWin,
  gameLoss,
  goalballPrepare,
  goalballThrowCenter,
  goalballThrowUp,
  goalballThrowDown,
  goalballBlock,
  goalballGoal,
  goalballCrowd,
  goalballTurnToThrow,
  goalballTurnToBlock,
  ninetyNineCardPlay,
  ninetyNineMyTurn,
  ninetyNineJack,
  ninetyNineShuffle,
  ninetyNineReach33Or66,
  ninetyNineReach99,
  ninetyNinePenalty33,
  ninetyNinePenalty66Or99,
}

final audioFeedbackProvider = Provider<AudioFeedbackService>((ref) {
  final service = AudioFeedbackService();
  ref.onDispose(service.dispose);
  return service;
});

/// **الطبقة الصوتية لمؤثر لعبة مستوردة (ع١٤).**
///
/// تختار المشغل الذي يُشغَّل عليه الصوت. والغرض **منع القطع بين أصوات يجب أن
/// تُسمع معاً**، لا توزيع الأصوات عبثاً. والتقسيم ثلاثي لأن الدلالة ثلاثية:
/// ما يجب أن يتراكب (قتال)، وما يجب أن يُسمع ولا يُقطع القتال (نقرات)،
/// وما هو إعلان قصير مستقلّ (تنبيه).
enum ImportedGameAudioLayer {
  /// قتال: إطلاق هجوم، إصابة، ضربة قاضية. **تتراكب ولا تقطع بعضها.**
  combat,

  /// تنبيه: تفعيل تأثير، انتقال مرحلة، بداية، إمداد. مستقلّ عن القتال.
  alert,

  /// واجهة: نقر استعلام، رفض إجراء. **لا تقطع قتالاً جارياً.**
  ui,
}

/// مشغل موسيقى ومشغل مؤثرات ومشغل مستقل لرمية كرة الهدف. فصل الرمية يمنع
/// صوت الصد أو الهدف من قطعها قبل لحظة الحسم الخادمية.
///
/// **ومؤثرات جزيرة الظلام على مشغل لكل ملف صوتي (ع١٥) — فلا يقطع صوتٌ صوتاً.**
///
/// والعلّة أقدم من العلاج: كانت الأصوات كلها (٤١ صوتاً) على مشغل واحد، و
/// `playImportedGameEffect` يبدأ بـ`stop()` — فكل صوت يقطع الذي قبله. والخادم
/// يُصدر **دفعات** من حدثين أو ثلاثة في اللحظة نفسها (`runner_attack_launched`
/// + `guardian_damaged`، و`guardian_defeated` + `finalist_qualified` +
/// `final_start`)، فكان يُسمع الأخير وحده. بل كان حدثٌ واحد يطلب صوتين معاً
/// (`runner_attack_hit` ثم `guardian_damaged`) فلم يُسمع أولهما قطّ.
///
/// **والتقسيم إلى ثلاث طبقات (ع١٤) كان إصلاحاً جزئياً لا حلاً:** منع القطع
/// **بين** الطبقات وأبقاه **داخلها** — والدفعات أعلاه كلها في طبقة واحدة. فالسؤال
/// الصحيح ليس «أيّ أصوات يجب أن تُسمع معاً» بل **«متى يجوز لصوت أن يقطع آخر؟»**
/// والجواب: **أبداً، إلا إذا كان الملف نفسه** — فتكرار الصوت ذاته ضغطةٌ ثانية
/// لا معلومةٌ ثانية، ولذلك تبقى `stop()` داخل `playImportedGameEffect`.
///
/// **وهذا التعميم لا اختراع:** كان الفصل موجوداً في كرة الهدف بثلاثة مشغلات
/// بتعليق صريح («فصل الرمية يمنع صوت الصد أو الهدف من قطعها») — وهو المبدأ نفسه،
/// لكنه لم يُعمَّم على جزيرة الظلام.
class AudioFeedbackService {
  final AudioPlayer _introPlayer = AudioPlayer();
  final AudioPlayer _effectPlayer = AudioPlayer(
    androidApplyAudioAttributes: false,
  );
  final AudioPlayer _goalballThrowPlayer = AudioPlayer(
    androidApplyAudioAttributes: false,
  );
  final AudioPlayer _goalballPreparePlayer = AudioPlayer(
    androidApplyAudioAttributes: false,
  );
  final AudioPlayer _goalballResolutionPlayer = AudioPlayer(
    androidApplyAudioAttributes: false,
  );
  final AudioPlayer _ninetyNinePlayer = AudioPlayer(
    androidApplyAudioAttributes: false,
  );
  final AudioPlayer _importedGameLoopPlayer = AudioPlayer(
    androidApplyAudioAttributes: false,
  );
  final AudioPlayer _importedGameEffectPlayer = AudioPlayer(
    androidApplyAudioAttributes: false,
  );
  final AudioPlayer _importedGameVoicePlayer = AudioPlayer(
    androidApplyAudioAttributes: false,
  );
  /// **مشغل واحد لكل ملف صوتي (ع١٥) — فلا يقطع صوتٌ صوتاً.**
  ///
  /// **العطل الذي أُغلق هنا:** كان للعبة المستوردة **ثلاثة** مشغلات (طبقات
  /// ع١٤)، فصار القطع ممنوعاً **بين** الطبقات وبقي **داخلها**. والخادم يبثّ
  /// الأحداث **دفعات** في اللحظة نفسها — مقيس: `guardian_defeated` +
  /// `finalist_qualified` + `final_start` — وكلها في طبقة واحدة ⇒ **آخر صوت
  /// وحده يُسمع**، والبقية تبدو «أصواتاً لا تعمل» وهي تُقطع في أول ميلي ثانية.
  /// وأسوأها حدثٌ واحد يطلب **صوتين معاً** (`runner_attack_hit` ثم
  /// `guardian_damaged`) فلم يُسمع الأول منذ كُتب.
  ///
  /// **والعلاج مشغلٌ لكل ملف**، يُنشأ عند **أول** استعمال ويُعاد استعماله
  /// بعدها — فلا إعادة فكّ ترميز، ولا مشغلٌ لصوتٍ لم يُشغَّل قط. وجزيرة الظلام
  /// فيها **٧٠** ملف صوت ⇒ **٧٠ مشغلاً كامناً على الأكثر** لا سبعين عاملاً.
  ///
  /// **ولا مشغل هنا للصوت المتكرّر نفسه:** نقرتان على الصوت ذاته تتقاسمان
  /// مشغلاً واحداً فيقطع الثاني الأول — وهذا **مقصود**: تكرار الصوت نفسه ليس
  /// معلومتين، بل ضغطة ثانية.
  ///
  /// و`_importedGameEffectPlayer` القديم باقٍ **لمن لا يُرسل طبقة** (الألعاب
  /// المستوردة الأخرى) فلا يتغيّر سلوكها حرفياً.
  final Map<String, AudioPlayer> _importedGameEffectPlayers =
      <String, AudioPlayer>{};
  final AudioPlayer _importedGameChoicePlayer = AudioPlayer(
    androidApplyAudioAttributes: false,
  );
  final AudioPlayer _doorPlayer = AudioPlayer(
    androidApplyAudioAttributes: false,
  );
  /// مشغّل مستقل لإعلانات دخول/خروج الأصدقاء (`friendEnteredGamePlanet` /
  /// `friendLeftGamePlanet`) حتى لا تقطعها نغمات دخول الغرف أو الاتصال (`_effectPlayer.stop()`).
  final AudioPlayer _socialPresencePlayer = AudioPlayer(
    androidApplyAudioAttributes: false,
  );
  final InternalAssetStore _assetStore = InternalAssetStore();

  bool _isDisposed = false;
  int _gameVolume = 80;

  /// **مستوى أصوات النظام والتنبيهات — وليس مستوى المحادثات.**
  ///
  /// كان هذا الحقل اسمه `_voiceVolume` ويُضبط من منزلق «مستوى صوت المحادثات»،
  /// فكان المنزلق يحكم **أمرين لا علاقة بينهما**: صوت الآخرين، وكل أصوات
  /// الواجهة (طرق الباب، فتح المايك، دخول الأعضاء، الرسائل، **ونغمة فقدان
  /// الاتصال**). فمن أسكته ليُسكت ضجيج غرفة مزدحمة أسكت معه نغمة فقدان اتصاله
  /// — وهي أهمّ نغمة في التطبيق، وتصل في اللحظة التي لا يستطيع فيها قراءة
  /// الشاشة. فانفصل الأمران: هذا الحقل لأصوات المنصّة، ومستوى المحادثات صار
  /// يذهب إلى محرّك الصوت الحي وحده (`setPlaybackVolume`).
  int _systemVolume = 80;
  DateTime? _lastDoorOpenAt;

  /// **مطفأة نغمة الاتصال: نغمة واحدة لكل حدث اتصال.**
  ///
  /// حدث اتصال واحد قد يكتشفه أكثر من مراقب في اللحظة نفسها: مراقب زمن
  /// الاستجابة (طلب HTTP) ووجود الغرفة (نبضة كل ٢٠ ثانية) — كلاهما يرى العودة
  /// نفسها، فيُشغّل كلٌّ منهما نغمته. فيسمع اللاعب نغمتين لنقرة واحدة، أو نغمة
  /// تقطع أختها فتبدو صوتاً مشوّهاً.
  ///
  /// **والكتم بنوع النغمة لا بالنافذة وحدها:** «فُقد» بعد «فُقد» تكرار يُسكَت،
  /// أما «استُعيد» بعد «فُقد» فيُسمع لأن معناه مختلف — وإسكاته يُخفي معلومة
  /// حقيقية (عاد الاتصال فعلًا). والمقارنة بالنوع تمنع ذلك.
  static const connectionSoundWindow = Duration(seconds: 3);
  AppSound? _lastConnectionSound;
  DateTime? _lastConnectionSoundAt;

  /// نغمة اتصالي أنا وحدها. تُستعمل في المطفأة والفحوص معاً.
  static bool isConnectionSound(AppSound sound) =>
      sound == AppSound.connectionLost || sound == AppSound.connectionRestored;

  /// **قرار الكتم في دالة نقية** — بلا حالة وبلا `DateTime.now()` في جوفها،
  /// فيمكن اختبارها بلا مشغّلات صوت: نُمرّر الزمن ونقرأ القرار.
  ///
  /// وكان القرار مدفوناً داخل دالّة تعتمد الساعة الحقيقية، فلم يكن ممكناً
  /// إثبات أن «استُعيد» بعد «فُقد» **يُسمع** — وهي الخاصية التي بُني عليها
  /// الفصل بين المعنيين. صار القرار الآن مقروءاً ومختبَراً.
  static bool shouldSuppressConnectionSound({
    required AppSound sound,
    required AppSound? lastSound,
    required DateTime? lastAt,
    required DateTime now,
    Duration window = connectionSoundWindow,
  }) {
    if (!isConnectionSound(sound)) return false;
    if (lastAt == null) return false;
    return sound == lastSound && now.difference(lastAt) < window;
  }

  /// يعيد `true` إن كان يجب **كتم** هذه النغمة لأن مثلها سُمع قبل قليل.
  bool _isDuplicateConnectionSound(AppSound sound) {
    // نغمة غير نغمة اتصال: لا تُقرأ ولا تُلمس حالة المطفأة.
    if (!isConnectionSound(sound)) return false;
    final now = DateTime.now();
    final duplicate = shouldSuppressConnectionSound(
      sound: sound,
      lastSound: _lastConnectionSound,
      lastAt: _lastConnectionSoundAt,
      now: now,
    );
    if (!duplicate) {
      _lastConnectionSound = sound;
      _lastConnectionSoundAt = now;
    }
    return duplicate;
  }

  Timer? _importedGameDuckingTimer;
  DateTime? _importedGameDuckUntil;
  String? _importedGameLoopAsset;
  double _importedGameLoopRelativeVolume = 1.0;
  double _importedGameChoiceRelativeVolume = 1.0;
  int _importedGameLoopOpSeq = 0;
  int _importedEffectsEpoch = 0;
  int _roomGameAudioEpoch = 0;
  final Map<AudioPlayer, double> _importedGamePlayerRelativeVolumes =
      <AudioPlayer, double>{};
  final Map<AudioPlayer, int> _importedGamePlayerOpSeq = <AudioPlayer, int>{};
  bool _importedGameDucked = false;
  bool? _activeEffectUsesGameVolume;
  int _goalballThrowExpectedEndAt = 0;
  int _lastGoalballPrepareAt = 0;
  /// طابور أصوات بطاقة ٩٩ — **محدود المهلة** لا سلسلة خام.
  ///
  /// كان `Future<void> _ninetyNineQueue = Future<void>.value();` ثم
  /// `_ninetyNineQueue = _ninetyNineQueue.catchError((_) {}).then((_) => …)`
  /// — **نفس الشكل المسموم** (انظر `core/async/serial_operation_queue.dart`).
  /// والأثر هنا: `_playNinetyNineSequenceNow` يستدعي مشغّل `just_audio` الأصلي
  /// (`setVolume` / `setSource` / `seek` / `play`) **بلا حدّ زمني**. ونداء أصلي
  /// واحد لا يعود يُبقي الذيل غير مكتمل للأبد ⇒ **تتوقف أصوات البطاقة لبقية
  /// الجلسة** بلا أن يشتكي أحد.
  ///
  /// **ولماذا ٣٠ث؟** أطول تسلسل مُقاس **٣** أصوات (بطاقة + جاك + نتيجة)، وكل
  /// صوت ينتظر انتهاءه بمهلة داخلية **٥ث** ⇒ أسوأ حالة مشروعة ≈ ١٦ث. فـ٣٠ث
  /// ≈ ضعف الهامش: تُشفي الطابور ولا تقطع تسلسلاً سليماً.
  final SerialOperationQueue _ninetyNineQueue = SerialOperationQueue(
    operationTimeout: const Duration(seconds: 30),
  );
  final SerialOperationQueue _importedVoiceQueue = SerialOperationQueue(
    operationTimeout: const Duration(seconds: 20),
  );
  int _importedVoiceGeneration = 0;
  final Map<String, bool> _voiceAssetAvailable = <String, bool>{};
  late final Future<void> _gameAudioConfiguration;

  AudioFeedbackService() {
    _gameAudioConfiguration = _configureGameAudioPlayers();
    _initSystemVolumeSync();
  }

  void _initSystemVolumeSync() {
    if (SystemAudioService.instance.isSupported) {
      unawaited(() async {
        final hw = await SystemAudioService.instance.getMediaVolume();
        if (hw != null) {
          _gameVolume = hw;
        }
      }());
    }
  }

  static const _gameAudioAttributes = AndroidAudioAttributes(
    contentType: AndroidAudioContentType.sonification,
    usage: AndroidAudioUsage.game,
  );

  Future<void> _configureGameAudioPlayers() async {
    try {
      await Future.wait([
        _effectPlayer.setAndroidAudioAttributes(_gameAudioAttributes),
        _goalballThrowPlayer.setAndroidAudioAttributes(_gameAudioAttributes),
        _goalballPreparePlayer.setAndroidAudioAttributes(_gameAudioAttributes),
        _goalballResolutionPlayer.setAndroidAudioAttributes(_gameAudioAttributes),
        _ninetyNinePlayer.setAndroidAudioAttributes(_gameAudioAttributes),
        _importedGameVoicePlayer.setAndroidAudioAttributes(
          const AndroidAudioAttributes(
            contentType: AndroidAudioContentType.speech,
            usage: AndroidAudioUsage.game,
          ),
        ),
        // **الطبقات الثلاث تُضبط معاً كوحدة (ع١٤).** وإغفال واحدة يعني مشغلاً
        // يُسمع بسمات نظام مختلفة عن أخوته — وهو عطل صوتي لا يظهر في فحص.
        for (final player in _importedGameEffectPlayerList)
          player.setAndroidAudioAttributes(_gameAudioAttributes),
      ]);
    } catch (_) {
      // تبقى المكتبة صالحة على المنصات التي لا تقدم سمات Android.
    }
  }

  /// **كل مشغلات مؤثرات اللعبة المستوردة في موضع واحد (ع١٤ · ع١٥).**
  ///
  /// تُقرأ في **خمسة** مواضع: ضبط سمات Android، والخفض عند الإعلان، ورفع الصوت
  /// بعده، وتغيير مستوى صوت اللعبة، والتحرير. ولو كُتب كل موضع بأسماء مشغلات
  /// صريحة لنُسي أحدها عند إضافة مشغل جديد — وهذا هو نفس صنف العطل المرقّم
  /// (ع٣): **حالة تُكتب ولا يُجدَّل لها من ينفّذها**. وهذا الإغفال بعينه هو ما
  /// جعل الخفض غير شامل فيبقى الصوت كاملاً تحت إعلان قارئ الشاشة.
  ///
  /// **وتُبنى في كل نداء لا مرة واحدة:** مشغلات الأصوات تُنشأ **أثناء اللعب**
  /// (مشغل لكل صوت)، فقائمةٌ مخزَّنة لحظة الإنشاء تبقى ناقصة أبداً.
  ///
  /// ويُضاف القديم `_importedGameEffectPlayer` لأنه يعمل للألعاب التي لا تُرسل
  /// طبقة؛ فإغفاله يعني مؤثراً لا يُوقف ولا يُخفض ولا يُحرَّر.
  List<AudioPlayer> get _importedGameEffectPlayerList => [
    _importedGameEffectPlayer,
    ..._importedGameEffectPlayers.values,
  ];

  /// **مشغل الصوت المطلوب: واحد لكل ملف صوتي (ع١٥).**
  ///
  /// و`layer` **لا يختار المشغل** — الملف هو المفتاح. فالطبقة كانت **تقنيناً**
  /// للقطع لا إلغاءً له، فبقي القطع داخل الطبقة الواحدة. والمفتاح بالملف يُلغيه
  /// فعلاً: صوتان مختلفان لا يتقاسمان مشغلاً أبداً، فلا يقطع أحدهما الآخر ولو
  /// وصلا في اللحظة نفسها.
  ///
  /// والسقوط إلى `_importedGameEffectPlayer` مقصود **لمن لا يُرسل طبقة**
  /// (الألعاب المستوردة الأخرى) فلا يتغيّر سلوكها حرفياً.
  Future<AudioPlayer> _importedGamePlayerFor(
    String assetPath,
    ImportedGameAudioLayer? layer,
  ) async {
    if (layer == null) return _importedGameEffectPlayer;
    final existing = _importedGameEffectPlayers[assetPath];
    if (existing != null) return existing;
    final player = AudioPlayer(androidApplyAudioAttributes: false);
    _importedGameEffectPlayers[assetPath] = player;
    // **والسمات تُضبط عند الإنشاء لا في `_configureGameAudioPlayers`:** تلك
    // تُنادى من الباني حيث لا وجود لمشغلات الأصوات بعد (فهي تُنشأ أثناء اللعب).
    // وإغفالها يعني مشغلاً يُسمع بسمات نظام مختلفة عن أخوته.
    try {
      await player.setAndroidAudioAttributes(_gameAudioAttributes);
    } catch (_) {
      // تبقى المكتبة صالحة على المنصات التي لا تقدّم سمات Android.
    }
    return player;
  }

  Future<void> _playDoorOpen({double speed = 1.0}) async {
    if (_isDisposed) return;
    try {
      await _doorPlayer.setSpeed(speed.clamp(0.5, 2.0).toDouble());
      if (_isDisposed) return;
      await _doorPlayer.setVolume(_systemVolume / 100);
      if (_isDisposed) return;
      await _setPlayerSource(_doorPlayer, _assetFor(AppSound.doorOpen));
      if (_isDisposed) return;
      await _doorPlayer.seek(Duration.zero);
      if (_isDisposed) return;
      await _doorPlayer.play();
    } catch (_) {}
  }

  Future<void> _playSocialPresence(AppSound sound, {double speed = 1.0}) async {
    if (_isDisposed) return;
    try {
      await _socialPresencePlayer.stop();
      if (_isDisposed) return;
      await _socialPresencePlayer.setSpeed(speed.clamp(0.5, 2.0).toDouble());
      if (_isDisposed) return;
      await _socialPresencePlayer.setVolume(_systemVolume / 100);
      if (_isDisposed) return;
      await _setPlayerSource(_socialPresencePlayer, _assetFor(sound));
      if (_isDisposed) return;
      await _socialPresencePlayer.seek(Duration.zero);
      if (_isDisposed) return;
      await _socialPresencePlayer.play();
    } on PlayerException {
      // عدم تشغيل المؤثر لا يجب أن يمنع الإعلان النصي التالي.
    } on PlayerInterruptedException {
      // طلب أحدث قطع الصوت السابق متوقع عند ورود دفعة متلاحقة.
    } catch (_) {}
  }

  Future<void> play(AppSound sound, {double speed = 1.0}) async {
    if (_isDisposed) {
      return;
    }
    // **المطفأة أولاً، وقبل أي عمل.** حدث اتصال واحد قد يصل من مراقبين
    // (مراقب البينغ ووجود الغرفة) في اللحظة نفسها، فتُسمع نغمتان لنقرة واحدة.
    if (_isDuplicateConnectionSound(sound)) {
      return;
    }
    if (sound == AppSound.doorOpen) {
      _lastDoorOpenAt = DateTime.now();
      await _playDoorOpen(speed: speed);
      return;
    }
    if (sound == AppSound.friendEnteredGamePlanet ||
        sound == AppSound.friendLeftGamePlanet) {
      await _playSocialPresence(sound, speed: speed);
      return;
    }
    try {
      final isGame = _isGameSound(sound);
      final roomEpoch = _roomGameAudioEpoch;
      if (isGame) await _gameAudioConfiguration;
      if (_isDisposed || (isGame && roomEpoch != _roomGameAudioEpoch)) return;
      _activeEffectUsesGameVolume = isGame;
      await _effectPlayer.stop();
      if (_isDisposed || (isGame && roomEpoch != _roomGameAudioEpoch)) return;
      await _effectPlayer.setSpeed(speed.clamp(0.5, 2.0).toDouble());
      if (_isDisposed || (isGame && roomEpoch != _roomGameAudioEpoch)) return;
      await _effectPlayer.setVolume((isGame ? _gameVolume : _systemVolume) / 100);
      if (_isDisposed || (isGame && roomEpoch != _roomGameAudioEpoch)) return;
      await _setPlayerSource(_effectPlayer, _assetFor(sound));
      if (_isDisposed || (isGame && roomEpoch != _roomGameAudioEpoch)) return;
      await _effectPlayer.seek(Duration.zero);
      if (_isDisposed || (isGame && roomEpoch != _roomGameAudioEpoch)) return;
      try {
        await _effectPlayer.play();
      } catch (e) {
        // play() بعد prepare قد يرمي، نعالجه هنا بدل Zone
        if (e is PlayerException || e is PlayerInterruptedException) rethrow;
      }
    } on PlayerException {
      // عدم تشغيل مؤثر صوتي لا يجب أن يمنع إكمال إجراء المستخدم.
    } on PlayerInterruptedException {
      // طلب أحدث قطع تشغيل الصوت السابق؛ السلوك المتوقع عند التنقل السريع.
    } catch (_) {
      // ملفات الأصوات الإضافية اختيارية إلى أن يضع المستخدم ملفاته الحقيقية.
    }
  }

  /// يشغّل تسلسل دخول الغرفة: صوت فتح الباب يليه صوت الانضمام للغرف الخاصة أو الاستئذان أو كلمة المرور،
  /// وصوت الانضمام فقط للغرف العامة.
  Future<void> playRoomEntrySequence({required bool isPrivateOrKnock}) async {
    if (_isDisposed) return;
    if (isPrivateOrKnock) {
      final now = DateTime.now();
      final recentlyPlayedDoor = _lastDoorOpenAt != null &&
          now.difference(_lastDoorOpenAt!) < const Duration(seconds: 3);

      if (!recentlyPlayedDoor) {
        _lastDoorOpenAt = now;
        await _playDoorOpen();
      }

      // ننتظر حتى اكتمال صوت فتح الباب على المشغّل المستقل قبل تشغيل نغمة الانضمام
      try {
        await _doorPlayer.playerStateStream
            .firstWhere((s) => s.processingState == ProcessingState.completed)
            .timeout(const Duration(seconds: 3));
      } catch (_) {
        final d = _doorPlayer.duration;
        if (d != null && d > Duration.zero) {
          final waitDuration = d > const Duration(seconds: 3) ? const Duration(seconds: 3) : d;
          await Future<void>.delayed(waitDuration);
        } else {
          await Future<void>.delayed(const Duration(milliseconds: 1000));
        }
      }

      if (_isDisposed) return;
      await play(AppSound.roomMemberJoined);
    } else {
      await play(AppSound.roomMemberJoined);
    }
  }

  /// يختار نسخة الرمية المقصوصة المطابقة لزمن الخادم من دون تغيير السرعة أو
  /// طبقة الصوت. لذلك تبقى أجراس الكرة طبيعية في كل مراحل الحماس.
  Future<void> playGoalballThrow({
    required AppSound fallbackSound,
    required num intervalMs,
  }) async {
    if (_isDisposed) return;
    final roomEpoch = _roomGameAudioEpoch;
    // إذا قام اللاعب بالتحضير والرمي في إيماءة سريعة واحدة أو تتابعية فائقة السرعة،
    // نضمن أن يسمع صوت التحضير أولاً قبل الرمي، ثم ينطلق صوت الرمي مندمجاً معه في نفس الثانية.
    final elapsedSincePrepare =
        DateTime.now().millisecondsSinceEpoch - _lastGoalballPrepareAt;
    if (elapsedSincePrepare >= 0 && elapsedSincePrepare < 330) {
      final waitMs = 330 - elapsedSincePrepare;
      await Future<void>.delayed(Duration(milliseconds: waitMs));
    }
    if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;

    final direction = switch (fallbackSound) {
      AppSound.goalballThrowUp => 'up',
      AppSound.goalballThrowDown => 'down',
      _ => 'center',
    };
    try {
      await _gameAudioConfiguration;
      if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;
      // **مراحل الإيقاع — مرآة `ballSoundTempoStagesMs` في `goalball_tempo.js`.**
      //
      // الخادم يرسل `ballSoundIntervalMs` وقد يختلف قليلاً عن المرحلة (بعد
      // إعادة حساب الرمية الواحدة مثلاً)، فنختار **أقرب** مرحلة بدل مطابقة
      // حرفية — وإلا فشل اختيار الملف وبقي الصوت الاحتياطي وحده.
      //
      // **وهذه القائمة يجب أن تُحدَّث مع الجدول الخادمي:** أي مرحلة يضيفها
      // الخادم ولا يجدها العميل تُقرَّب إلى أقرب مرحلة موجودة، فيُشغَّل ملف
      // بزمن مختلف عن المُعلَن فتتزحزح نافذة الصدّ. القيم الآن [1000, 900,
      // 850, 800] مطابقة للخادم حرفياً.
      const stages = [1000, 900, 850, 800];
      final stage = stages.reduce(
        (closest, candidate) =>
            (candidate - intervalMs).abs() < (closest - intervalMs).abs()
            ? candidate
            : closest,
      );
      final assetPath =
          'assets/audio/games/goalball/goalball_throw_${direction}_${stage}_stereo.wav';
      await _goalballThrowPlayer.setVolume(_gameVolume / 100);
      await _goalballThrowPlayer.stop();
      if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;
      await _setPlayerSource(_goalballThrowPlayer, assetPath);
      if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;

      await _goalballThrowPlayer.setSpeed(1.0);
      await _goalballThrowPlayer.seek(Duration.zero);
      if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;
      unawaited(_goalballThrowPlayer.play());
      _goalballThrowExpectedEndAt =
          DateTime.now().millisecondsSinceEpoch + intervalMs.round();
    } on PlayerException {
      await play(fallbackSound);
    } on PlayerInterruptedException {
      // تقاطع الرمية الأحدث للصوت السابق متوقع أثناء اللعب السريع.
    } catch (_) {
      await play(fallbackSound);
    }
  }

  /// يبدأ الصد أو الهدف عند نهاية الرمية الزمنية المتوقعة، من دون انتظار بث
  /// موضع المشغل أو حدث اكتماله. هذا يمنع الفجوة المصطنعة بعد قرار الخادم،
  /// مع إبقاء الرمية في مشغل مستقل من دون قطع أو تغيير جودة.
  int goalballResolutionStartAt() {
    final now = DateTime.now().millisecondsSinceEpoch;
    return _goalballThrowExpectedEndAt > now
        ? _goalballThrowExpectedEndAt
        : now;
  }

  Future<void> playGoalballResolution(AppSound sound) async {
    if (_isDisposed) return;
    final roomEpoch = _roomGameAudioEpoch;
    // **اللحظة المطلوبة تُقرأ أولاً، والتجهيز يقع قبل الانتظار لا بعده.**
    final startAt = goalballResolutionStartAt();
    try {
      await _gameAudioConfiguration;
      if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;

      // **التجهيز كامل هنا — والانتظار بعده — ثم `play()` وحده في اللحظة.**
      //
      // **العطل المقيس الذي جاء هذا الترتيب لإصلاحه:** كان الانتظار يقع
      // **أولاً**، ثم يُجهَّز المشغّل بعده. والتجهيز ليس مجانياً: فيه
      // `_setPlayerSource` التي تنادي `resolveLocalPath` ثم `setFilePath` —
      // وكلاهما **نداء منصّة** يُكلّف زمناً. فيبدأ صوت الصد متأخراً بمقدار ذلك
      // الزمن بعد نهاية صوت الكرة تماماً ⇒ **فجوة صمت مسموعة**، وهي شكوى
      // اللاعب: «عندما أصد يسمع صوت صمت، حينها يسمع صوت الصد … لا أريد أي
      // فجوات بين نهاية الكرة والهدف أو نهاية الكرة والصد».
      //
      // فصار التجهيز أثناء ما تبقّى من صوت الكرة (وهو وقت ميّت أصلاً)، ولم
      // يبقَ في اللحظة الحرجة إلا `play()`. وأثر ذلك مقيس بالفرق بين زمن
      // التجهيز وزمن `play()` وحده.
      //
      // **ولا خطر من `stop()` المبكر هنا:** الرمية التالية لا تأتي قبل مدة
      // صوت الكرة (‎≥800ms‎) وصوت الحسم أقصر منها (‎≈330ms‎ للصد و‎≈819ms‎
      // للهدف)، فالحسم السابق يكون قد انتهى قبل أن يصل التالي.
      await _goalballResolutionPlayer.setVolume(_gameVolume / 100);
      await _goalballResolutionPlayer.setSpeed(1.0);
      await _goalballResolutionPlayer.stop();
      if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;
      await _setPlayerSource(_goalballResolutionPlayer, _assetFor(sound));
      if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;
      await _goalballResolutionPlayer.seek(Duration.zero);
      if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;

      // **والانتظار يُحسب الآن** — بعد التجهيز — فلا يُخصم زمن التجهيز من
      // اللحظة المطلوبة، ولا يبدأ الصوت متأخراً.
      final remaining =
          startAt - DateTime.now().millisecondsSinceEpoch;
      if (remaining > 0) {
        await Future<void>.delayed(Duration(milliseconds: remaining));
      }
      if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;
      unawaited(_goalballResolutionPlayer.play());
    } on PlayerException {
      await play(sound);
    } on PlayerInterruptedException {
      // تقاطع الحسم الأحدث متوقع.
    } catch (_) {
      await play(sound);
    }
  }

  /// يشغل صوت التحضير فوراً على مشغل مستقل كي لا يتأخر خلف الرمية أو يقطع المؤثرات.
  Future<void> playGoalballPrepare() async {
    if (_isDisposed) return;
    final roomEpoch = _roomGameAudioEpoch;
    _lastGoalballPrepareAt = DateTime.now().millisecondsSinceEpoch;
    try {
      await _gameAudioConfiguration;
      if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;
      await _goalballPreparePlayer.setVolume(_gameVolume / 100);
      await _goalballPreparePlayer.setSpeed(1.0);
      await _goalballPreparePlayer.stop();
      if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;
      await _setPlayerSource(
        _goalballPreparePlayer,
        _assetFor(AppSound.goalballPrepare),
      );
      if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;
      await _goalballPreparePlayer.seek(Duration.zero);
      if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;
      unawaited(_goalballPreparePlayer.play());
    } on PlayerException {
      await play(AppSound.goalballPrepare);
    } on PlayerInterruptedException {
      // تقاطع التحضير الأحدث متوقع.
    } catch (_) {
      await play(AppSound.goalballPrepare);
    }
  }

  /// أصوات 99 لها مشغل مستقل حتى لا تقطع صوت البطاقة صوت الميكروفون أو الغرفة.
  /// لا تتغير سرعة الملف أو ترميزه؛ التسلسل ينتظر نهاية المؤثر السابق فقط.
  Future<void> playNinetyNineSequence(List<AppSound> sounds) async {
    if (_isDisposed || sounds.isEmpty) return;
    final roomEpoch = _roomGameAudioEpoch;
    return _ninetyNineQueue.run(
      () => _playNinetyNineSequenceNow(sounds, roomEpoch),
    );
  }

  Future<void> _playNinetyNineSequenceNow(
    List<AppSound> sounds,
    int roomEpoch,
  ) async {
    if (_isDisposed || sounds.isEmpty || roomEpoch != _roomGameAudioEpoch) {
      return;
    }
    try {
      await _gameAudioConfiguration;
      if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;
      await _ninetyNinePlayer.setVolume(_gameVolume / 100);
      await _ninetyNinePlayer.setSpeed(1.0);
      for (final sound in sounds) {
        if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;
        await _setPlayerSource(_ninetyNinePlayer, _assetFor(sound));
        if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;
        await _ninetyNinePlayer.seek(Duration.zero);
        if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;
        await _ninetyNinePlayer.play();
        if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;
        // انتظار انتهاء الملف بدل القطع الفوري — ننتظر processingState completed أو المدة
        try {
          await _ninetyNinePlayer.playerStateStream.firstWhere((s) => s.processingState == ProcessingState.completed).timeout(const Duration(seconds: 5));
        } catch (_) {
          final d = _ninetyNinePlayer.duration;
          if (d != null) await Future<void>.delayed(d);
        }
        if (_isDisposed || roomEpoch != _roomGameAudioEpoch) return;
      }
    } on PlayerException {
      // لا توقف المباراة إن تعذر تشغيل مؤثر إضافي.
    } on PlayerInterruptedException {
      // الحدث الأحدث يملك الأولوية عند مغادرة الغرفة أو إيقاف اللعبة.
    } catch (_) {}
  }

  Future<void> _setPlayerSource(AudioPlayer player, String assetPath) async {
    final localPath = await _assetStore.resolveLocalPath(assetPath);
    if (localPath != null) {
      await player.setFilePath(localPath);
    } else {
      await player.setAsset(assetPath);
    }
  }

  /// يشغل حلقة بيئية للعبة مستوردة باستخدام المشغل المركزي نفسه.
  /// غياب الملف أو فشل التشغيل لا يوقف اللعب أو إعلانات قارئ الشاشة.
  Future<void> startImportedGameLoop(
    String assetPath, {
    double relativeVolume = 1.0,
  }) async {
    if (_isDisposed || assetPath.trim().isEmpty) return;
    final opSeq = ++_importedGameLoopOpSeq;
    try {
      await _gameAudioConfiguration;
      if (_isDisposed || opSeq != _importedGameLoopOpSeq) return;
      final clamped = relativeVolume.clamp(0.0, 1.0);
      if (_importedGameLoopAsset == assetPath && _importedGameLoopPlayer.playing) {
        // حتى لو نفس الملف، حدث الصوت إذا تغير
        if ((_importedGameLoopRelativeVolume - clamped).abs() > 0.01) {
          _importedGameLoopRelativeVolume = clamped;
          await _importedGameLoopPlayer.setVolume(_importedGameVolume(clamped));
        }
        return;
      }
      _importedGameLoopAsset = assetPath;
      _importedGameLoopRelativeVolume = clamped;
      await _importedGameLoopPlayer.stop();
      if (_isDisposed || opSeq != _importedGameLoopOpSeq) return;
      await _importedGameLoopPlayer.setLoopMode(LoopMode.one);
      if (_isDisposed || opSeq != _importedGameLoopOpSeq) return;
      await _importedGameLoopPlayer.setVolume(
        _importedGameVolume(clamped),
      );
      if (_isDisposed || opSeq != _importedGameLoopOpSeq) return;
      await _setPlayerSource(_importedGameLoopPlayer, assetPath);
      if (_isDisposed || opSeq != _importedGameLoopOpSeq) return;
      await _importedGameLoopPlayer.seek(Duration.zero);
      if (_isDisposed || opSeq != _importedGameLoopOpSeq) return;
      unawaited(_importedGameLoopPlayer.play());
    } on PlayerException {
      // الصوت داعم فقط؛ لا يمنع اللعب عند غياب أصل اختياري.
    } on PlayerInterruptedException {
      // إيقاف الحلقة عند تبديل المرحلة أو مغادرة الغرفة متوقع.
    } catch (_) {
      // تظل اللعبة قابلة للوصول بالنص والإيماءات.
    }
  }

  Future<void> stopImportedGameLoop() async {
    _importedGameLoopOpSeq++;
    _importedGameLoopAsset = null;
    if (!_isDisposed) {
      await _importedGameLoopPlayer.stop();
    }
  }

  /// يشغل مؤثرًا قصيرًا مرتبطًا بحدث سلطوي من لعبة مستوردة.
  ///
  /// **والمشغل الآن لكل ملف صوتي (ع١٥)، وهذا هو إصلاح «أصوات كثيرة لا تعمل».**
  /// كان القطع ممنوعاً **بين** الطبقات وباقياً **داخلها**، فدفعةٌ من الخادم
  /// تضمّ ثلاثة أحداث في طبقة واحدة لا يُسمع منها إلا الأخير. والآن لا يتقاسمان
  /// مشغلاً أبداً، فيُسمع كلٌّ منها كاملاً.
  ///
  /// و`layer` باقٍ للتمييز الدلالي: **بلا تمريره يبقى السلوك القديم حرفياً**
  /// (مشغل واحد لكل المؤثرات) فلا تتأثّر الألعاب المستوردة الأخرى.
  ///
  /// **و`stop()` أدناه باقية عن قصد:** إعادة تشغيل **الملف نفسه** يجب أن تبدأ
  /// من أوله (نقرة جديدة = صوت جديد)، لا أن تُشغِّل نسخة فوق نسخة.
  Future<void> playImportedGameEffect(
    String assetPath, {
    double relativeVolume = 1.0,
    double speed = 1.0,
    ImportedGameAudioLayer? layer,
  }) async {
    if (_isDisposed || assetPath.trim().isEmpty) return;
    final effectsEpoch = _importedEffectsEpoch;
    final player = await _importedGamePlayerFor(assetPath, layer);
    // **والإنشاء غير متزامن، فقد يقع التحرير أو إيقاف المؤثرات أثناءه.**
    if (_isDisposed || _importedEffectsEpoch != effectsEpoch) return;
    final opSeq = (_importedGamePlayerOpSeq[player] ?? 0) + 1;
    _importedGamePlayerOpSeq[player] = opSeq;
    final clampedRel = relativeVolume.clamp(0.0, 1.0);
    _importedGamePlayerRelativeVolumes[player] = clampedRel;
    bool aborted() =>
        _isDisposed ||
        _importedEffectsEpoch != effectsEpoch ||
        _importedGamePlayerOpSeq[player] != opSeq;
    try {
      await _gameAudioConfiguration;
      if (aborted()) return;
      await player.stop();
      if (aborted()) return;
      await player.setLoopMode(LoopMode.off);
      await player.setSpeed(speed.clamp(0.5, 2.0).toDouble());
      await player.setVolume(_importedGameVolume(clampedRel));
      if (aborted()) return;
      try {
        await _setPlayerSource(player, assetPath);
      } catch (_) {
        if (aborted()) return;
        if (assetPath.contains('rps_countdown_')) {
          final basePath = assetPath.replaceAll(
            RegExp(r'rps_countdown_[a-z]{2}'),
            'rps_countdown',
          );
          try {
            await _setPlayerSource(player, basePath);
            if (aborted()) return;
            await player.seek(Duration.zero);
            if (aborted()) return;
            unawaited(player.play());
            return;
          } catch (_) {}
        }
        if (assetPath.endsWith('.mp3')) {
          final wavPath = '${assetPath.substring(0, assetPath.length - 4)}.wav';
          await _setPlayerSource(player, wavPath);
        } else if (assetPath.endsWith('.wav')) {
          final mp3Path = '${assetPath.substring(0, assetPath.length - 4)}.mp3';
          await _setPlayerSource(player, mp3Path);
        } else {
          rethrow;
        }
      }
      if (aborted()) return;
      await player.seek(Duration.zero);
      if (aborted()) return;
      unawaited(player.play());
    } on PlayerException {
      // مؤثر اختياري؛ الإعلان النصي هو البديل.
    } on PlayerInterruptedException {
      // أحدث حدث يملك الأولوية.
    } catch (_) {}
  }

  /// يوقف كافة المؤثرات الصوتية للعبة المستوردة فوراً.
  ///
  /// **وكل مشغلات الأصوات داخلة في «كافة» (ع١٤ · ع١٥).** وإغفالها يعني مؤثراً
  /// يبقى يعمل بعد انتهاء المباراة أو بعد الخروج من اللوحة — صوتٌ بلا صاحبه،
  /// وهو أوضح عطل يسمعه المستخدم ويظنّه «صوتاً لا يعمل» أو «صوتاً عالقاً».
  /// **والمشغلات تُنشأ أثناء اللعب**، فالقائمة تُبنى في كل نداء لتشمل ما أُنشئ
  /// بعد آخر نداء — وإلا بقي صوتٌ عالقاً بلا أن يوقفه أحد.
  Future<void> stopImportedGameEffects() async {
    _importedEffectsEpoch++;
    _importedVoiceGeneration++;
    _importedGameDuckingTimer?.cancel();
    _importedGameDuckingTimer = null;
    _importedGameDuckUntil = null;
    _importedGameDucked = false;
    final players = _importedGameEffectPlayerList;
    for (final player in players) {
      _importedGamePlayerOpSeq[player] =
          (_importedGamePlayerOpSeq[player] ?? 0) + 1;
    }
    if (!_isDisposed) {
      await Future.wait([
        _importedGameChoicePlayer.stop(),
        _importedGameVoicePlayer.stop(),
        for (final player in players) player.stop(),
      ]);
    }
  }

  /// يوقف جميع أصوات الألعاب داخل الغرفة فوراً عند الخروج أو الانتقال لغرفة أخرى
  /// (ألعاب مستوردة + كرة الهدف + ٩٩ + مؤثر/موسيقى لعبة نشطة).
  Future<void> stopAllRoomGameAudio() async {
    _roomGameAudioEpoch++;
    final stopGameEffect = _activeEffectUsesGameVolume == true;
    if (stopGameEffect) {
      _activeEffectUsesGameVolume = false;
    }
    await Future.wait<void>([
      stopImportedGameLoop(),
      stopImportedGameEffects(),
      if (!_isDisposed) ...[
        _introPlayer.stop(),
        _goalballThrowPlayer.stop(),
        _goalballPreparePlayer.stop(),
        _goalballResolutionPlayer.stop(),
        _ninetyNinePlayer.stop(),
        if (stopGameEffect) _effectPlayer.stop(),
      ],
    ]);
  }

  /// يتحقّق دون خطأ ظاهر هل الملف الصوتي متاح في حزمة الأصول أو التخزين المحلي.
  Future<bool> _hasImportedAsset(String assetPath) async {
    final cached = _voiceAssetAvailable[assetPath];
    if (cached == true) return true;
    final localPath = await _assetStore.resolveLocalPath(assetPath);
    if (localPath != null) {
      _voiceAssetAvailable[assetPath] = true;
      return true;
    }
    if (cached == false) return false;
    try {
      await rootBundle.load(assetPath);
      _voiceAssetAvailable[assetPath] = true;
      return true;
    } catch (_) {
      _voiceAssetAvailable[assetPath] = false;
      return false;
    }
  }

  /// يشغّل سلسلة مقاطع نطق الذكاء الاصطناعي بالتتابع مع خفض تلقائي لأجواء اللعبة.
  ///
  /// يعيد `false` فوراً إن غاب أي مقطع من الحزمة حتى يسقط المتصل إلى محرك النطق
  /// الاحتياطي بسلاسة دون صمت.
  Future<bool> playImportedGameVoiceSequence(
    List<String> assetPaths, {
    bool interrupt = false,
  }) async {
    if (_isDisposed || assetPaths.isEmpty) return false;
    for (final path in assetPaths) {
      if (!await _hasImportedAsset(path)) return false;
    }
    final generation = interrupt
        ? ++_importedVoiceGeneration
        : _importedVoiceGeneration;
    if (interrupt) {
      try {
        await _importedGameVoicePlayer.stop();
      } catch (_) {}
    }
    unawaited(
      _importedVoiceQueue.run(
        () => _playImportedVoiceSequenceNow(assetPaths, generation),
      ),
    );
    return true;
  }

  Future<void> _playImportedVoiceSequenceNow(
    List<String> assetPaths,
    int generation,
  ) async {
    if (_isDisposed || generation != _importedVoiceGeneration) return;
    try {
      await _gameAudioConfiguration;
      if (_isDisposed || generation != _importedVoiceGeneration) return;
      unawaited(
        duckImportedGameAudio(duration: const Duration(seconds: 6)),
      );
      await _importedGameVoicePlayer.setLoopMode(LoopMode.off);
      await _importedGameVoicePlayer.setSpeed(1.0);
      await _importedGameVoicePlayer.setVolume((_gameVolume / 100).clamp(0.0, 1.0));
      for (final assetPath in assetPaths) {
        if (_isDisposed || generation != _importedVoiceGeneration) return;
        await _setPlayerSource(_importedGameVoicePlayer, assetPath);
        if (_isDisposed || generation != _importedVoiceGeneration) return;
        await _importedGameVoicePlayer.seek(Duration.zero);
        if (_isDisposed || generation != _importedVoiceGeneration) return;
        await _importedGameVoicePlayer.play();
        if (_isDisposed || generation != _importedVoiceGeneration) return;
        try {
          await _importedGameVoicePlayer.playerStateStream
              .firstWhere((s) => s.processingState == ProcessingState.completed)
              .timeout(const Duration(seconds: 8));
        } catch (_) {
          final d = _importedGameVoicePlayer.duration;
          if (d != null) await Future<void>.delayed(d);
        }
      }
      if (!_isDisposed && generation == _importedVoiceGeneration) {
        await _restoreImportedGameAudio();
      }
    } on PlayerException {
      // يسقط المستمع إلى القناة الاحتياطية عند تعذر تشغيل مقطع صوتي.
    } on PlayerInterruptedException {
      // مقاطعة جملة أحدث أو إيقاف اللعبة.
    } catch (_) {}
  }

  /// يوقف مؤثراً واحداً بعينه عند إلغاء تفاعله مبكراً (كإفلات زرّ فتح الإمداد).
  Future<void> stopImportedGameEffect(String assetPath) async {
    if (_isDisposed || assetPath.trim().isEmpty) return;
    final player = _importedGameEffectPlayers[assetPath];
    if (player == null) return;
    _importedGamePlayerOpSeq[player] =
        (_importedGamePlayerOpSeq[player] ?? 0) + 1;
    await player.stop();
  }

  /// يشغل صوت اختيار الحركة (حجر، ورقة، مقص) على مشغل صوتي مخصص
  /// كي لا يتم كتمه أو مقاطعته بمؤثرات اللعبة الأخرى أو تكتكة العداد.
  Future<void> playImportedGameChoice(
    String assetPath, {
    double relativeVolume = 1.0,
  }) async {
    if (_isDisposed || assetPath.trim().isEmpty) return;
    final effectsEpoch = _importedEffectsEpoch;
    final clampedRel = relativeVolume.clamp(0.0, 1.0);
    _importedGameChoiceRelativeVolume = clampedRel;
    try {
      await _gameAudioConfiguration;
      if (_isDisposed || _importedEffectsEpoch != effectsEpoch) return;
      await _importedGameChoicePlayer.stop();
      if (_isDisposed || _importedEffectsEpoch != effectsEpoch) return;
      await _importedGameChoicePlayer.setLoopMode(LoopMode.off);
      await _importedGameChoicePlayer.setSpeed(1.0);
      await _importedGameChoicePlayer.setVolume(
        _importedGameVolume(clampedRel),
      );
      if (_isDisposed || _importedEffectsEpoch != effectsEpoch) return;
      try {
        await _setPlayerSource(_importedGameChoicePlayer, assetPath);
      } catch (_) {
        if (_isDisposed || _importedEffectsEpoch != effectsEpoch) return;
        if (assetPath.endsWith('.mp3')) {
          final wavPath = '${assetPath.substring(0, assetPath.length - 4)}.wav';
          await _setPlayerSource(_importedGameChoicePlayer, wavPath);
        } else if (assetPath.endsWith('.wav')) {
          final mp3Path = '${assetPath.substring(0, assetPath.length - 4)}.mp3';
          await _setPlayerSource(_importedGameChoicePlayer, mp3Path);
        } else {
          rethrow;
        }
      }
      if (_isDisposed || _importedEffectsEpoch != effectsEpoch) return;
      await _importedGameChoicePlayer.seek(Duration.zero);
      if (_isDisposed || _importedEffectsEpoch != effectsEpoch) return;
      unawaited(_importedGameChoicePlayer.play());
    } on PlayerException {
      // مؤثر اختياري؛ الإعلان النصي هو البديل.
    } on PlayerInterruptedException {
      // أحدث حدث يملك الأولوية.
    } catch (_) {}
  }

  /// يخفض صوت لعبة مستوردة مؤقتًا أثناء إعلان قارئ الشاشة.
  Future<void> duckImportedGameAudio({
    Duration duration = const Duration(milliseconds: 1400),
  }) async {
    if (_isDisposed) return;
    final candidateUntil = DateTime.now().add(duration);
    final effectiveUntil =
        _importedGameDuckUntil != null &&
            _importedGameDuckUntil!.isAfter(candidateUntil)
        ? _importedGameDuckUntil!
        : candidateUntil;
    _importedGameDuckUntil = effectiveUntil;
    _importedGameDucked = true;
    _importedGameDuckingTimer?.cancel();
    await _applyImportedGameVolumes();
    final wait = effectiveUntil.difference(DateTime.now());
    _importedGameDuckingTimer = Timer(
      wait.isNegative ? Duration.zero : wait,
      () {
        unawaited(_restoreImportedGameAudio());
      },
    );
  }

  Future<void> _restoreImportedGameAudio() async {
    if (_isDisposed || !_importedGameDucked) return;
    _importedGameDuckUntil = null;
    _importedGameDucked = false;
    await _applyImportedGameVolumes();
  }

  /// **الموضع الواحد الذي يضبط صوت كل مشغلات اللعبة المستوردة (ع١٤ · ع١٥).**
  ///
  /// كان الخفض والرفع يعدّان المشغلات بأسمائها في موضعين منفصلين. ولو أُضيفت
  /// مشغلات الأصوات بلا تحديث الموضعين لَبقي صوتها **كاملاً تحت إعلان قارئ
  /// الشاشة** — فتُطمس الجملة التي جُعل الخفض لأجلها. وهذا أسوأ من العطل
  /// الأصلي: **الخفض بلا شمول يُلغي غرضه.** فالتوحيد هنا شرطُ صحّة لا تنظيف.
  ///
  /// **ولا يُوقف صوتاً جارياً:** `setVolume` يعمل على المشغل وهو يشتغل، فالمؤثر
  /// الذي بدأ قبل الإعلان يُخفض ثم يعود — وهذا هو المقصود.
  Future<void> _applyImportedGameVolumes() async {
    if (_isDisposed) return;
    await Future.wait([
      _importedGameLoopPlayer.setVolume(
        _importedGameVolume(_importedGameLoopRelativeVolume),
      ),
      // **والقديم `_importedGameEffectPlayer` داخل القائمة**، فلا يُعدّ هنا
      // مرّة ثانية (والتكرار يخفضه مرّتين فلا يُسمع).
      _importedGameChoicePlayer.setVolume(
        _importedGameVolume(_importedGameChoiceRelativeVolume),
      ),
      for (final player in _importedGameEffectPlayerList)
        player.setVolume(
          _importedGameVolume(_importedGamePlayerRelativeVolumes[player] ?? 1.0),
        ),
    ]);
  }

  double _importedGameVolume(double relativeVolume) {
    final duck = _importedGameDucked ? 0.22 : 1.0;
    return ((_gameVolume / 100) * relativeVolume * duck).clamp(0.0, 1.0);
  }

  Future<void> startIntroLoop() async {
    if (_isDisposed) {
      return;
    }
    try {
      await _introPlayer.stop();
      await _introPlayer.setVolume(_gameVolume / 100);
      await _introPlayer.setLoopMode(LoopMode.one);
      await _setPlayerSource(
        _introPlayer,
        'assets/audio/system/game_intro_loop.mp3',
      );

      await _introPlayer.seek(Duration.zero);
      unawaited(_introPlayer.play());
    } on PlayerException {
      // يسقط التطبيق بصمت إلى واجهة قابلة للوصول عند غياب محرك الصوت.
    } on PlayerInterruptedException {
      // لا تؤثر مقاطعة موسيقى البداية في إتاحة الواجهة أو التنقل.
    }
  }

  Future<void> stopIntroLoop() async {
    if (!_isDisposed) {
      await _introPlayer.stop();
    }
  }

  Future<void> updateGameVolume(int percentage) async {
    _gameVolume = percentage.clamp(0, 100);
    unawaited(SystemAudioService.instance.setMediaVolume(_gameVolume));
    if (!_isDisposed) {
      await Future.wait([
        _introPlayer.setVolume(_gameVolume / 100),
        _goalballThrowPlayer.setVolume(_gameVolume / 100),
        _goalballPreparePlayer.setVolume(_gameVolume / 100),
        _goalballResolutionPlayer.setVolume(_gameVolume / 100),
        _ninetyNinePlayer.setVolume(_gameVolume / 100),
        _importedGameVoicePlayer.setVolume(_gameVolume / 100),
        _importedGameLoopPlayer.setVolume(
          _importedGameVolume(_importedGameLoopRelativeVolume),
        ),
        // **والقديم `_importedGameEffectPlayer` داخل القائمة (ع١٥)**، فلا
        // يُعدّ هنا مرّة ثانية.
        // **و`_importedGameChoicePlayer` كان غائباً هنا (ع١٤).** فصوت اختيار
        // الحركة لا يتأثّر بمستوى صوت اللعبة: يبقى بمستواه القديم مهما حرّك
        // اللاعب الشريط. وإضافته ليست تجميلاً بل إلحاقه ببقية مؤثرات اللعبة.
        _importedGameChoicePlayer.setVolume(
          _importedGameVolume(_importedGameChoiceRelativeVolume),
        ),
        for (final player in _importedGameEffectPlayerList)
          player.setVolume(
            _importedGameVolume(_importedGamePlayerRelativeVolumes[player] ?? 1.0),
          ),
        if (_activeEffectUsesGameVolume == true)
          _effectPlayer.setVolume(_gameVolume / 100),
      ]);
    }
  }

  /// **يضبط أصوات المنصّة — ولا علاقة له بمستوى المحادثات.**
  ///
  /// وكان اسمه `updateVoiceVolume` ويُنادى من منزلق «مستوى صوت المحادثات»،
  /// فمن خفض المحادثات ليُسكت الآخرين خفض معه نغمات فقدان الاتصال. ومستوى
  /// المحادثات الحقيقي يُطبَّق في `voiceRoomController.setPlaybackVolume` على
  /// محرّك الصوت الحي، وهو موضعه الصحيح.
  Future<void> updateSystemVolume(int percentage) async {
    _systemVolume = percentage.clamp(0, 100);
    if (!_isDisposed) {
      if (_activeEffectUsesGameVolume != true) {
        await _effectPlayer.setVolume(_systemVolume / 100);
      }
      await Future.wait([
        _doorPlayer.setVolume(_systemVolume / 100),
        _socialPresencePlayer.setVolume(_systemVolume / 100),
      ]);
    }
  }

  Future<void> dispose() async {
    if (_isDisposed) {
      return;
    }
    _isDisposed = true;
    _importedGameLoopOpSeq++;
    _importedVoiceGeneration++;
    _importedGamePlayerOpSeq.clear();
    _importedGamePlayerRelativeVolumes.clear();
    _voiceAssetAvailable.clear();
    _importedGameDuckingTimer?.cancel();
    await Future.wait<void>([
      _introPlayer.dispose(),
      _effectPlayer.dispose(),
      _doorPlayer.dispose(),
      _socialPresencePlayer.dispose(),
      _goalballThrowPlayer.dispose(),
      _goalballPreparePlayer.dispose(),
      _goalballResolutionPlayer.dispose(),
      _ninetyNinePlayer.dispose(),
      _importedGameVoicePlayer.dispose(),
      _importedGameLoopPlayer.dispose(),
      for (final player in _importedGameEffectPlayerList) player.dispose(),
      _importedGameChoicePlayer.dispose(),
    ]);
  }

  bool _isGameSound(AppSound sound) => switch (sound) {
    AppSound.gameStarted ||
    AppSound.gameStopped ||
    AppSound.gameWin ||
    AppSound.gameLoss ||
    AppSound.goalballPrepare ||
    AppSound.goalballThrowCenter ||
    AppSound.goalballThrowUp ||
    AppSound.goalballThrowDown ||
    AppSound.goalballBlock ||
    AppSound.goalballGoal ||
    AppSound.goalballCrowd ||
    AppSound.goalballTurnToThrow ||
    AppSound.goalballTurnToBlock ||
    AppSound.ninetyNineCardPlay ||
    AppSound.ninetyNineMyTurn ||
    AppSound.ninetyNineJack ||
    AppSound.ninetyNineShuffle ||
    AppSound.ninetyNineReach33Or66 ||
    AppSound.ninetyNineReach99 ||
    AppSound.ninetyNinePenalty33 ||
    AppSound.ninetyNinePenalty66Or99 => true,
    _ => false,
  };

  String _assetFor(AppSound sound) => switch (sound) {
    AppSound.loginSuccess => 'assets/audio/system/login_success.mp3',
    AppSound.doorKnock => 'assets/audio/rooms/door_knock.mp3',
    AppSound.doorOpen => 'assets/audio/rooms/door_open.mp3',
    AppSound.microphoneOpened => 'assets/audio/voice/microphone_opened.mp3',
    AppSound.microphoneClosed => 'assets/audio/voice/microphone_closed.mp3',
    AppSound.roomMadePublic => 'assets/audio/rooms/room_made_public.mp3',
    AppSound.roomMadePrivate => 'assets/audio/rooms/room_made_private.mp3',
    AppSound.connectionLost => 'assets/audio/connection/connection_lost.mp3',
    AppSound.connectionRestored =>
      'assets/audio/connection/connection_restored.mp3',
    AppSound.maintenanceStarted =>
      'assets/audio/system/maintenance_started.mp3',
    AppSound.roomMemberJoined => 'assets/audio/rooms/room_member_joined.mp3',
    AppSound.roomMemberLeft => 'assets/audio/rooms/room_member_left.mp3',
    AppSound.roomMemberKicked => 'assets/audio/rooms/room_member_kicked.mp3',
    AppSound.roomMemberBanned => 'assets/audio/rooms/room_member_banned.mp3',
    AppSound.roomOwnerAssigned => 'assets/audio/rooms/room_owner_assigned.mp3',
    AppSound.gameManagerAssigned =>
      'assets/audio/rooms/game_manager_assigned.mp3',
    AppSound.spectatorModeEnabled =>
      'assets/audio/rooms/spectator_mode_enabled.mp3',
    // **إسكات عضو ورفع الإسكات عنه صوت واحد — `moderationChanged`.** وكان
    // هنا عضوان (`memberMuted` و`memberUnmuted`) يشيران إلى ملفين في
    // `rooms/` **لا وجود لهما بأي امتداد منذ أول التزام**، فكان الصوت صامتاً
    // بلا أي خطأ ظاهر. وحُذفا لأن الصوت الصحيح قائم ومستعمل بالفعل في
    // `room_moderation_screen.dart` حين يكتم **المالك** عضواً أو يرفع الكتم
    // عنه: الإجراء واحد فالاسم واحد والصوت واحد. والإعلان المنطوق بعده
    // (`Accessibility.announce`) هو الذي ينطق النتيجة بعينها، لا المؤثر.
    AppSound.friendRequestSent => 'assets/audio/social/friend_request_sent.mp3',
    AppSound.friendEnteredGamePlanet =>
      'assets/audio/social/friend_entered_gameplanet.mp3',
    AppSound.friendLeftGamePlanet =>
      'assets/audio/social/friend_left_gameplanet.mp3',
    AppSound.inviteSent => 'assets/audio/social/invite_sent.mp3',
    AppSound.inviteReceived => 'assets/audio/social/invite_received.mp3',
    AppSound.messageSent => 'assets/audio/social/message_sent.mp3',
    AppSound.messageReceived => 'assets/audio/social/message_received.mp3',
    AppSound.moderationChanged => 'assets/audio/social/moderation_changed.mp3',
    AppSound.gameStarted => 'assets/audio/system/game_started.mp3',
    AppSound.gameStopped => 'assets/audio/system/game_stopped.mp3',
    AppSound.gameWin => 'assets/audio/system/game_win.mp3',
    AppSound.gameLoss => 'assets/audio/system/game_loss.mp3',
    AppSound.goalballPrepare =>
      'assets/audio/games/goalball/goalball_prepare_stereo.wav',
    // **مرحلة البداية (1000ms) هي الاحتياطي** — مطابقة لـ
    // `initialBallSoundIntervalMs` في `goalball_tempo.js`. كان الاحتياطي
    // 1500 وهو أبطأ من أي مرحلة اليوم، فكان يمدّد الرمية لو نُودي عليه.
    AppSound.goalballThrowCenter =>
      'assets/audio/games/goalball/goalball_throw_center_1000_stereo.wav',
    AppSound.goalballThrowUp =>
      'assets/audio/games/goalball/goalball_throw_up_1000_stereo.wav',
    AppSound.goalballThrowDown =>
      'assets/audio/games/goalball/goalball_throw_down_1000_stereo.wav',
    AppSound.goalballBlock =>
      'assets/audio/games/goalball/goalball_block_stereo.wav',
    AppSound.goalballGoal =>
      'assets/audio/games/goalball/goalball_goal_stereo.wav',
    AppSound.goalballCrowd =>
      'assets/audio/games/goalball/crowd_goal.wav',
    AppSound.ninetyNineCardPlay =>
      'assets/audio/games/ninety_nine/game99_card_play_stereo.wav',
    AppSound.ninetyNineMyTurn =>
      'assets/audio/games/ninety_nine/game99_my_turn_stereo.wav',
    AppSound.ninetyNineJack =>
      'assets/audio/games/ninety_nine/game99_jack_stereo.wav',
    AppSound.ninetyNineShuffle =>
      'assets/audio/games/ninety_nine/game99_shuffle_cards_stereo.wav',
    AppSound.ninetyNineReach33Or66 =>
      'assets/audio/games/ninety_nine/game99_reach_33_66_stereo.wav',
    AppSound.ninetyNineReach99 =>
      'assets/audio/games/ninety_nine/game99_reach_99_stereo.wav',
    AppSound.ninetyNinePenalty33 =>
      'assets/audio/games/ninety_nine/game99_penalty_33_stereo.wav',
    AppSound.ninetyNinePenalty66Or99 =>
      'assets/audio/games/ninety_nine/game99_penalty_66_99_stereo.wav',
    AppSound.goalballTurnToThrow =>
      'assets/audio/games/goalball/turn_to_throw.wav',
    AppSound.goalballTurnToBlock =>
      'assets/audio/games/goalball/turn_to_block.wav',
  };
}
