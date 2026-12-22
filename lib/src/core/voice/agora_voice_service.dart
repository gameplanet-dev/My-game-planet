import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:audio_session/audio_session.dart';
import 'package:crypto/crypto.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../shared/models/app_settings.dart';
import 'agora_token_client.dart';
import 'personal_mute_logic.dart';
import 'spatial_audio_layout.dart';
import 'voice_foreground_service.dart';

/// يحسب نفس معرّف Agora الرقمي المشتق ثابتاً من معرّف Firebase للمستخدم
int agoraUidForUserId(String userId) {
  final bytes = utf8.encode(userId);
  final digest = sha256.convert(bytes).bytes;
  final byteData = ByteData.sublistView(Uint8List.fromList(digest));
  final number = byteData.getUint32(0, Endian.big);
  if (number != 0) return number;
  final second = byteData.getUint32(4, Endian.big);
  return second != 0 ? second : 1;
}

/// أقصى شدّة صوت يرسلها Agora في `onAudioVolumeIndication`.
const int kAgoraMaxVolume = 255;

/// العتبة التي يعتبرها Agora «كلاماً» — مُبقاة كما كانت في منطق الإشارة
/// الثنائية القديم حتى لا يتغيّر سلوك `speakingUids` إطلاقاً.
const int kAgoraSpeakingVolumeThreshold = 10;

/// يحوّل شدّة صوت Agora (‎0–255‎) إلى مستوى ‎0.0–1.0‎ بمنحنى إدراكي.
///
/// **لماذا منحنى لا نسبة خطية؟** صوت الكلام الطبيعي يقع حول ‎40–120‎ من
/// ‎255‎، أي ‎0.16–0.47‎ لو قسمنا قسمة خطية. حلقة تتنفّس داخل هذا المدى
/// الضيّق تبدو شبه ساكنة، فتفقد الفكرة كلها معناها. الجذر التربيعي يرفع
/// المنطقة الوسطى إلى ‎0.40–0.69‎ فيصير للحلقة مدى واضح، مع الحفاظ على
/// الشرطين الضروريين: **الترتيب محفوظ** (ما يزيد يبقى يزيد) و**الصفر
/// صفر** (الصمت لا يرسم توهّجاً).
double normalizeAudioLevel(int volume) {
  if (volume <= 0) return 0;
  final linear = (volume / kAgoraMaxVolume).clamp(0.0, 1.0);
  return math.sqrt(linear);
}

/// يحدّد هل جهاز الصوت المتصل سماعة رأس/أذن/بلوتوث يعزل مخرجه عن الميكروفون.
// ignore: experimental_member_use
bool isHeadphoneAudioDeviceType(AudioDeviceType type) =>
    // ignore: experimental_member_use
    type == AudioDeviceType.wiredHeadphones ||
    // ignore: experimental_member_use
    type == AudioDeviceType.wiredHeadset ||
    // ignore: experimental_member_use
    type == AudioDeviceType.bluetoothA2dp ||
    // ignore: experimental_member_use
    type == AudioDeviceType.bluetoothSco ||
    // ignore: experimental_member_use
    type == AudioDeviceType.bluetoothLe ||
    // ignore: experimental_member_use
    type == AudioDeviceType.usbAudio;

/// خطة التقاط المايك المشتقّة تلقائياً من جودة الصوت وحالة السماعات.
class AgoraMicCapturePlan {
  const AgoraMicCapturePlan({
    required this.profile,
    required this.scenario,
    required this.ainsMode,
    required this.recordingSignalVolume,
    required this.equalizationBands,
    required this.agcEnabled,
  });

  final AudioProfileType profile;
  final AudioScenarioType scenario;
  final AudioAinsMode ainsMode;
  final int recordingSignalVolume;
  final Map<AudioEqualizationBandFrequency, int> equalizationBands;
  final bool agcEnabled;
}

/// يحسب إعدادات الالتقاط المثلى دون إضافة خيارات زائدة في الواجهة:
/// - مع السماعات والجودة العالية/القصوى: يفتح سيناريو `GameStreaming` (48 kHz
///   بلا ضغط المكالمات)، يعطّل ضخّ `AGC` البرمجي، ويرفع الكسب اللطيف + معادل دافئ.
/// - عبر مكبر الهاتف أو الدرجة المتوازنة: يُبقي `Chatroom` و`AGC` لضمان عدم
///   التقاط قارئ الشاشة TalkBack.
AgoraMicCapturePlan buildAgoraMicCapturePlan({
  required VoiceQuality quality,
  required bool headphonesConnected,
  required bool beautifierEnabled,
}) {
  final profile = switch (quality) {
    VoiceQuality.balanced => AudioProfileType.audioProfileSpeechStandard,
    VoiceQuality.high => AudioProfileType.audioProfileMusicHighQuality,
    VoiceQuality.maximum => AudioProfileType.audioProfileMusicHighQualityStereo,
  };

  final useWidebandHeadsetMode =
      headphonesConnected && quality != VoiceQuality.balanced;
  final scenario = useWidebandHeadsetMode
      ? AudioScenarioType.audioScenarioGameStreaming
      : AudioScenarioType.audioScenarioChatroom;

  final ainsMode = quality == VoiceQuality.balanced
      ? AudioAinsMode.ainsModeAggressive
      : AudioAinsMode.ainsModeBalanced;

  final recordingSignalVolume = useWidebandHeadsetMode ? 115 : 105;

  // نفعّل معادلاً ناعماً يوضح مخارج الحروف فقط عندما لا يكون التجميل مفعّلاً
  // لتجنب تراكب التضخيم مع ultraHighQualityVoice.
  final applySubtleWarmthEq =
      quality != VoiceQuality.balanced && !beautifierEnabled;
  final equalizationBands = <AudioEqualizationBandFrequency, int>{
    AudioEqualizationBandFrequency.audioEqualizationBand62:
        applySubtleWarmthEq ? -2 : 0,
    AudioEqualizationBandFrequency.audioEqualizationBand250:
        applySubtleWarmthEq ? 1 : 0,
    AudioEqualizationBandFrequency.audioEqualizationBand4k:
        applySubtleWarmthEq ? 2 : 0,
    AudioEqualizationBandFrequency.audioEqualizationBand8k:
        applySubtleWarmthEq ? 1 : 0,
  };

  return AgoraMicCapturePlan(
    profile: profile,
    scenario: scenario,
    ainsMode: ainsMode,
    recordingSignalVolume: recordingSignalVolume,
    equalizationBands: equalizationBands,
    agcEnabled: !useWidebandHeadsetMode,
  );
}

enum AgoraVoiceSignalType {
  joined,
  joinRejected,
  failed,
  networkQuality,
  audioLatency,
  tokenRefreshRequired,
  volumeIndication,
  userMuteAudio,

  /// رُفض إذن التقاط الشاشة — فمشاركة صوت الهاتف لم تبدأ (أو توقّفت).
  ///
  /// **ولماذا إشارة لا قيمة إرجاع فقط؟** لأن الرفض قد يصل **بعد** أن يعود
  /// `togglePhoneAudioSharing`، إذ إن `startScreenCapture` يعود قبل أن يجيب
  /// المستخدم. فبلا هذه الإشارة يُعلن نجاح لم يقع ولا يعرف أحد أنه لم يقع.
  phoneAudioPermissionDenied,
}

class AgoraVoiceSignal {
  const AgoraVoiceSignal._(
    this.type, {
    this.message,
    this.latencyMs,
    this.qualityLabel,
    this.isConnectionLost = false,
    this.speakingUids,
    this.isLocalSpeaking,
    this.speakingLevels = const <int, double>{},
    this.localLevel = 0,
    this.remoteUid,
    this.isMuted,
  });

  const AgoraVoiceSignal.joined() : this._(AgoraVoiceSignalType.joined);
  const AgoraVoiceSignal.joinRejected()
    : this._(AgoraVoiceSignalType.joinRejected);
  const AgoraVoiceSignal.failed(String message)
    : this._(AgoraVoiceSignalType.failed, message: message);
  const AgoraVoiceSignal.networkQuality(
    String label, {
    bool isConnectionLost = false,
  }) : this._(
         AgoraVoiceSignalType.networkQuality,
         qualityLabel: label,
         isConnectionLost: isConnectionLost,
       );
  const AgoraVoiceSignal.audioLatency(int latencyMs)
    : this._(AgoraVoiceSignalType.audioLatency, latencyMs: latencyMs);
  const AgoraVoiceSignal.tokenRefreshRequired()
    : this._(AgoraVoiceSignalType.tokenRefreshRequired);

  /// إشارة مؤشر الصوت.
  ///
  /// [speakingUids] و[isLocalSpeaking] يجيبان سؤال «هل يتحدث؟» فقط، وهما
  /// مُبقى عليهما بنفس دلالتهما القديمة تماماً لأن `isLocalSpeaking` يغذّي
  /// مؤقتات الخمول وإنهاء الجلسة الصوتية.
  ///
  /// [speakingLevels] و[localLevel] تضيفان السؤال الثاني: **بأي شدّة؟**
  /// وهي ما يجعل حلقة المتحدث تتنفّس مع الصوت بدل أن تومض وتنطفئ.
  /// القيم مُطبَّعة إلى ‎0.0–1.0‎ بـ[normalizeAudioLevel].
  const AgoraVoiceSignal.volumeIndication({
    required Set<int> speakingUids,
    required bool isLocalSpeaking,
    Map<int, double> speakingLevels = const <int, double>{},
    double localLevel = 0,
  }) : this._(
         AgoraVoiceSignalType.volumeIndication,
         speakingUids: speakingUids,
         isLocalSpeaking: isLocalSpeaking,
         speakingLevels: speakingLevels,
         localLevel: localLevel,
       );
  const AgoraVoiceSignal.userMuteAudio({
    required int remoteUid,
    required bool muted,
  }) : this._(
         AgoraVoiceSignalType.userMuteAudio,
         remoteUid: remoteUid,
         isMuted: muted,
       );
  const AgoraVoiceSignal.phoneAudioPermissionDenied()
    : this._(AgoraVoiceSignalType.phoneAudioPermissionDenied);

  final AgoraVoiceSignalType type;
  final String? message;
  final int? latencyMs;
  final String? qualityLabel;
  final bool isConnectionLost;
  final Set<int>? speakingUids;
  final bool? isLocalSpeaking;

  /// شدّة صوت كل متحدث مبلَّغ عنه، بمفتاح معرّف Agora الرقمي (‎0.0–1.0‎).
  final Map<int, double> speakingLevels;

  /// شدّة صوت المستخدم الحالي (‎0.0–1.0‎).
  final double localLevel;

  final int? remoteUid;
  final bool? isMuted;
}

/// طبقة الصوت الحي. لا تحفظ شهادة Agora أو رمزها؛ تستقبل رمزاً قصير العمر
/// مخصصاً للمستخدم والغرفة من خدمة خادمية موثقة.
class AgoraVoiceService {
  AgoraVoiceService(this._onSignal);

  final void Function(AgoraVoiceSignal) _onSignal;
  RtcEngine? _engine;
  LocalSpatialAudioEngine? _spatialAudioEngine;
  RtcEngineEventHandler? _eventHandler;
  bool _acceptEvents = false;
  int _eventGeneration = 0;
  int? _activeEventGeneration;
  bool _isDisposing = false;
  bool _inChannel = false;
  Completer<void>? _leaveCompleter;

  /// توزيع جهات أصوات المتحدثين — منطق خالص قابل للاختبار.
  final SpatialAudioLayout _spatialLayout = SpatialAudioLayout();

  /// هل الصوت المكاني مفعَّل على هذا الاتصال؟ يُقرأ عند الانضمام، ويُحرس
  /// به إسناد المواضع حتى لا نمرّر إلى المحرّك ما لم يُطلب.
  bool _spatialAudioEnabled = false;
  VoiceQuality _lastQuality = VoiceQuality.high;
  bool _lastSpatialAudio = false;
  bool _lastBeautifierEnabled = false;
  bool _headphonesConnected = false;
  StreamSubscription<AudioDevicesChangedEvent>? _audioDevicesSub;

  /// معرّفات المتحدثين البعيدين الحاضرين الآن.
  ///
  /// **لماذا نحتفظ بها؟** لأن `onUserJoined` يُبلّغ عن **الحدث** لا عن
  /// **الحالة**. فحين يُفعَّل الخيار في أثناء مكالمة جارية لن تصل أحداث
  /// انضمام جديدة، ولا سبيل لمعرفة من في الغرفة إلا من هذه المجموعة.
  final Set<int> _remoteUids = <int>{};

  /// هل مشاركة صوت الهاتف قائمة الآن؟ تُقرأ عند الإيقاف وعند إعادة البناء.
  bool _phoneAudioSharing = false;

  /// مستوى صوت الالتقاط (‎0–100‎) — يُطبَّق على `captureSignalVolume`.
  ///
  /// **ولا تُهمَل القيمة:** كانت `updatePhoneAudioVolume` جسمها فارغاً، فالشريط
  /// يُعرض ويُنطق ويُحرَّك **ولا يغيّر شيئاً**. والقيمة هنا تُمرَّر عند البدء
  /// وعند كل تغيير، فتصير للشريط وظيفة فعلاً.
  int _phoneAudioVolume = 100;

  /// آخر نتيجة إذن التقاط الشاشة — تُقرأ لعرض السبب بدل «تعذّر» المبهمة.
  bool _phoneAudioPermissionDenied = false;

  /// هل رُفض إذن التقاط الشاشة في آخر محاولة؟
  bool get phoneAudioPermissionDenied => _phoneAudioPermissionDenied;

  /// هل مشاركة صوت الهاتف قائمة الآن؟
  bool get phoneAudioSharing => _phoneAudioSharing;

  /// مستوى صوت الالتقاط المطلوب (‎0–100‎) — يُقرأ ليعرضه الحوار عند إعادة فتحه.
  int get phoneAudioVolume => _phoneAudioVolume;

  /// لغة إشعار الخدمة الأمامية — تُمرَّر قبل بدء مشاركة الصوت.
  ///
  /// **ولماذا هنا؟** لأن مشاركة صوت الهاتف قد تبدأ والخدمة الأمامية متوقفة
  /// (من أوقف «العمل في الخلفية»)، فيجب تشغيلها بلغة المستخدم لا بلغة افتراضية.
  AppLanguage _foregroundLanguage = AppLanguage.arabic;

  /// يُحدّث لغة إشعار الخدمة الأمامية. يُنادى عند تغيير الإعداد أو الانضمام.
  void setForegroundLanguage(AppLanguage language) {
    _foregroundLanguage = language;
  }

  Future<void> join({
    required AgoraVoiceCredentials credentials,
    VoiceQuality quality = VoiceQuality.high,
    bool spatialAudio = false,
    bool voiceBeautifierEnabled = false,
  }) async {
    _lastQuality = quality;
    _lastSpatialAudio = spatialAudio;
    _lastBeautifierEnabled = voiceBeautifierEnabled;
    final microphonePermission = await Permission.microphone.request();
    if (microphonePermission.isPermanentlyDenied) {
      // Use AppStrings.errorText key for localization instead of raw StateError
      throw StateError(
        'يرجى تفعيل إذن الميكروفون من إعدادات النظام',
      ); // AppStrings.errorText should wrap this key for translation
    }
    if (!microphonePermission.isGranted) {
      throw StateError(
        'يرجى السماح بالميكروفون',
      ); // mapped via AppStrings.errorText
    }
    await _initializeIfNeeded(
      credentials.appId,
      quality: quality,
      spatialAudio: spatialAudio,
    );
    final engine = _engine;
    if (engine == null) {
      throw StateError('voice engine not initialized');
    }
    _registerEventHandler(engine);
    _acceptEvents = true;
    try {
      try {
        await engine.enableLocalAudio(true);
      } catch (_) {}
      final role = credentials.canPublish
          ? ClientRoleType.clientRoleBroadcaster
          : ClientRoleType.clientRoleAudience;
      await engine.setClientRole(role: role);
      // يبدأ الاتصال مكتوماً دائماً؛ بعد إشارة الانضمام يقرر المتحكم فتحه
      // وفق إعداد المستخدم. وضع الكتم قبل join يمنع سباقاً يعيد كتم الميكروفون
      // بعد تطبيق خيار الفتح التلقائي.
      await engine.muteLocalAudioStream(true);

      // تطبيق تجميل الصوت قبل دخول الغرفة
      await updateVoiceBeautifier(voiceBeautifierEnabled);

      // مهلة وجيزة تضمن اكتمال أي مغادرة سابقة في المحرك الأصلي لـ Agora وتفادي errJoinChannelRejected (-17)
      await Future<void>.delayed(const Duration(milliseconds: 200));
      try {
        final session = await AudioSession.instance;
        await session.setActive(true);
      } catch (_) {}
      await engine.joinChannel(
        token: credentials.token,
        channelId: credentials.channelId,
        uid: credentials.uid,
        options: ChannelMediaOptions(
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
          clientRoleType: role,
          publishMicrophoneTrack: credentials.canPublish,
          autoSubscribeAudio: true,
        ),
      );
    } catch (_) {
      await leave();
      rethrow;
    }
  }

  Future<void> setMicrophoneMuted(bool muted) async {
    final engine = _engine;
    if (engine != null) {
      await engine.muteLocalAudioStream(muted);
    }
  }

  Future<void> setListeningSuspended(bool suspended) async {
    final engine = _engine;
    if (engine != null) {
      await engine.muteAllRemoteAudioStreams(suspended);
    }
  }

  /// يغيّر سماع كل الأصوات البعيدة على هذا الجهاز، ولا يمس ميكروفون العضو.
  Future<void> setPlaybackVolume(int percentage) async {
    final engine = _engine;
    if (engine != null) {
      await engine.adjustPlaybackSignalVolume(percentage.clamp(0, 400));
    }
  }

  /// يُطبّق إعدادات الجودة والصوت المكاني فورياً عند تغيّرها في الإعدادات والمستخدم في الغرفة.
  Future<void> updateVoiceQuality(
    VoiceQuality quality, {
    bool spatialAudio = false,
  }) async {
    _lastQuality = quality;
    _lastSpatialAudio = spatialAudio;
    await _applyVoiceQuality(quality, spatialAudio: spatialAudio);
  }

  /// يغيّر تجميل الصوت (Voice Beautifier) فورياً.
  Future<void> updateVoiceBeautifier(bool beautifierEnabled) async {
    _lastBeautifierEnabled = beautifierEnabled;
    final engine = _engine;
    if (engine == null) return;

    try {
      await engine.setVoiceBeautifierPreset(
        beautifierEnabled
            ? VoiceBeautifierPreset.ultraHighQualityVoice
            : VoiceBeautifierPreset.voiceBeautifierOff,
      );
    } catch (_) {}
    final plan = buildAgoraMicCapturePlan(
      quality: _lastQuality,
      headphonesConnected: _headphonesConnected,
      beautifierEnabled: _lastBeautifierEnabled,
    );
    await _applyLocalMicEqualization(engine, plan.equalizationBands);
  }

  /// يغيّر سماع **مستخدم بعينه** على هذا الجهاز وحده.
  ///
  /// **الفرق عن `setPlaybackVolume` جوهري:** ذاك يخفض الأصوات كلها بعد الخلط،
  /// وهذا يخفض تدفقاً واحداً قبل الخلط فلا يمس أحداً سواه. وعليه يقوم الإسكات
  /// الشخصي: المكتم يستمر في الكلام، والبقية يسمعونه، وصاحب هذا النداء وحده
  /// لا يسمعه. **ولا يعلم به أحد** لأنه لا يخرج من هذا الجهاز.
  ///
  /// **نطاق الصوت `[0,400]`:** الصفر كتم تام، والمئة الأصل. ونمشي على التوثيق
  /// لا على التخمين، فالقيم فوق 400 يرفضها المحرك.
  ///
  /// **و`0` لا `muteRemoteAudioStream`:** خفض الصوت إلى صفر يبقي الاشتراك في
  /// التدفق قائماً، فرفع الصوت لاحقاً نداء واحد. أما قطع الاشتراك فقد يجعل
  /// الطرف الآخر يسمع صمتاً غير متوقع عند العودة، ويحتاج استئنافاً لا كتماً.
  ///
  /// **ولا تُبتلع الأخطاء هنا:** `false` إشارة إلى أن النتيجة لم تُطبَّق، وعلى
  /// المستدعي أن يُعلن للمستخدم أن الكتم لم ينجح بدل أن يتركه يظن أنه نجح
  /// ويتساءل لماذا يسمع صوتاً قال إنه كتمه.
  Future<bool> setUserPlaybackVolume({
    required String userId,
    required int volume,
  }) async {
    final engine = _engine;
    if (engine == null) return false;
    try {
      await engine.adjustUserPlaybackSignalVolume(
        uid: agoraUidForUserId(userId),
        volume: volume.clamp(0, 400),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// يفعّل أو يُعطّل توزيع جهات أصوات المتحدثين ديناميكياً أثناء المكالمة.
  Future<void> updateSpatialAudio(bool enabled) async {
    final engine = _engine;
    if (engine != null) {
      await _applySpatialAudio(engine, enabled);
    }
  }

  /// يعيد تطبيق الإسكات الشخصي على متحدث عاد إلى الغرفة.
  ///
  /// **العطل الذي يمنعه:** خفض الصوت يسري على المحرك الجاري. فإذا خرج العضو
  /// وعاد — أو تغيّرت الغرفة — بُني المحرك من جديد وضاع الخفض، فيسمع صاحب
  /// الجهاز من قال إنه كتمه. ولا خطأ يظهر ولا رسالة: صوت يعود فحسب.
  ///
  /// **ويُقرأ من `_personalMutedUids` في الخدمة لا من متحكم الواجهة:** هذه
  /// دالة محرك تُنادى من معالج حدث قد يقع قبل أن تُحدَّث الواجهة، فلو قرأت من
  /// المتحكم لسبقت التسجيل. فالحقيقة عند من يملك الصوت، والمتحكم يعكسها.
  Future<void> _reapplyPersonalMuteFor(int remoteUid) async {
    if (_personalMutedUids.isEmpty) return;
    final engine = _engine;
    if (engine == null) return;
    for (final userId in _personalMutedUids) {
      if (agoraUidForUserId(userId) == remoteUid) {
        await engine.adjustUserPlaybackSignalVolume(
          uid: remoteUid,
          volume: personalMuteSilentVolume,
        );
        return;
      }
    }
  }

  /// يُسجّل من كتمه صاحب هذا الجهاز (بمعرّفات Firebase لا أرقام Agora).
  ///
  /// **والسجل هنا لا في الواجهة وحدها:** `_reapplyPersonalMuteFor` يحتاجه في
  /// مسار المحرك، وهو أسرع من دورة إعادة بناء الواجهة. فتبقى الواجهة تعكس
  /// الحالة، وتبقى الحقيقة عند من يُنفّذ النداء.
  final Set<String> _personalMutedUids = <String>{};

  /// يضيف أو يزيل عضواً من قائمة المكتمين على هذا الجهاز.
  ///
  /// **ولا يُخبر أحداً:** لا كتابة في Firestore ولا إشارة في الغرفة. لو خرج
  /// هذا السجل من الجهاز لعلم المكتم أنه مكتم، وذلك **بالضبط** ما يُفسد
  /// الميزة: يخلق نزاعاً على أمر يخصّ سماع شخص واحد لصوت شخص واحد.
  void setPersonalMuted(String userId, bool muted) {
    final id = userId.trim();
    if (id.isEmpty) return;
    if (muted) {
      _personalMutedUids.add(id);
    } else {
      _personalMutedUids.remove(id);
    }
  }

  /// هل هذا العضو مكتوم على هذا الجهاز؟
  bool isPersonalMuted(String userId) =>
      _personalMutedUids.contains(userId.trim());

  /// من هو مكتوم على هذا الجهاز، للقراءة في الواجهة.
  Set<String> get personalMutedUids =>
      Set<String>.unmodifiable(_personalMutedUids);

  /// يمسح كل الكتم الشخصي، ويعيد صوت من كُتم في المحرّك.
  ///
  /// **ولا يكفي تفريغ المجموعة:** من كُتم صوته صار `volume: 0` في المحرّك
  /// فعلاً، فمسح المجموعة وحدها يترك الصوت صامتاً بلا سبب ظاهر في الواجهة —
  /// زر «سماع» مع صوت مكتوم. فتُعاد لكل عضو موجود قيمة الصوت الكاملة.
  ///
  /// **ومتى تُنادى:** عند انتهاء جلسة الصوت كاملة (`disconnect`) أو عند
  /// الانتقال إلى غرفة أخرى. الكتم الشخصي قرارٌ في جلسة سماع، ولا معنى لحمله
  /// إلى جلسة لم يبدأها صاحبه.
  Future<void> clearPersonalMuted() async {
    if (_personalMutedUids.isEmpty) return;
    final engine = _engine;
    if (engine != null) {
      for (final userId in _personalMutedUids.toList()) {
        try {
          await engine.adjustUserPlaybackSignalVolume(
            uid: agoraUidForUserId(userId),
            volume: 100,
          );
        } catch (_) {}
      }
    }
    _personalMutedUids.clear();
  }

  Future<void> renewToken(String token, {bool canPublish = true}) async {
    final engine = _engine;
    if (engine != null) {
      await engine.renewToken(token);
      await engine.setClientRole(
        role: canPublish
            ? ClientRoleType.clientRoleBroadcaster
            : ClientRoleType.clientRoleAudience,
      );
      await engine.updateChannelMediaOptions(
        ChannelMediaOptions(
          clientRoleType: canPublish
              ? ClientRoleType.clientRoleBroadcaster
              : ClientRoleType.clientRoleAudience,
          publishMicrophoneTrack: canPublish,
          publishScreenCaptureAudio: canPublish && _phoneAudioSharing,
        ),
      );
    }
  }

  Future<void> leave() async {
    final engine = _engine;
    if (engine == null) return;
    _acceptEvents = false;
    _activeEventGeneration = ++_eventGeneration;
    // ── التقاط صوت الهاتف يُوقف فعلاً، لا تُصفَّر رايته فقط ─────────────
    //
    // كان السطر `_phoneAudioSharing = false;` وحده. والراية تصفيرٌ في الذاكرة
    // لا أمر للمحرّك: `MediaProjection` يبقى يلتقط صوت النظام، والخدمة
    // الأمامية تبقى تُعلن نوع التقاط الشاشة. والأثر على مستخدم الكفيف أسوأ
    // من كلفة نداءين: الصوت يستمر في البثّ بعد مغادرة الغرفة، ولا يرى شارة
    // تُذكّره بأنه لا يزال يُبَثّ.
    //
    // **وقبل `leaveChannel`:** بعدها لا يبقى ما يُوقف عليه الالتقاط.
    if (_phoneAudioSharing) {
      await _rollbackPhoneAudioSharing();
    }
    // الغرفة تُفارَق ⇒ لا معنى لمواضع متحدثين غادروا. إبقاؤها يعني أن
    // اللاعب التالي في الغرفة يرث جهة سلفه ويُحرم من جهة حرّة.
    //
    // **والمواضع تُمسح من المحرّك لا من الجدول وحده:** كان `_spatialLayout.clear()`
    // يُفرّغ الخريطة المحلية ويترك المحرّك يحتفظ بمواضع من لم يعد — فلا يعيد
    // إسناد موضع جديد لمن يدخل بعدهم إلا إن تجاوز مقعده.
    if (_spatialAudioEngine != null) {
      try {
        await _spatialAudioEngine!.clearRemotePositions();
      } catch (_) {}
    }
    _spatialLayout.clear();
    _remoteUids.clear();
    _phoneAudioSharing = false;
    _phoneAudioPermissionDenied = false;
    // إيقاف مسار التقاط الصوت العتادي وخفض الدور إلى مستمع قبل مغادرة القناة
    // هذا يحرر قفل AudioRecord في OpenSL ES بنظام أندرويد ويمنع ETIMEDOUT (110)
    // عند الانتقال السريع بين الغرف.
    try {
      await engine.muteLocalAudioStream(true);
      await engine.enableLocalAudio(false);
      await engine.setClientRole(role: ClientRoleType.clientRoleAudience);
    } catch (_) {}
    final leaveCompleter = _inChannel ? Completer<void>() : null;
    if (leaveCompleter != null) {
      _leaveCompleter = leaveCompleter;
    }
    try {
      await engine.leaveChannel();
      if (leaveCompleter != null) {
        // ننتظر إشارة onLeaveChannel الفعلية قبل السماح بالانضمام التالي
        // لتجنب errJoinChannelRejected (-17) عند التبديل السريع بين الغرف.
        await leaveCompleter.future.timeout(
          const Duration(milliseconds: 1200),
          onTimeout: () {},
        );
      }
    } finally {
      _inChannel = false;
      if (identical(_leaveCompleter, leaveCompleter)) {
        _leaveCompleter = null;
      }
      _unregisterEventHandler(engine);
      try {
        final session = await AudioSession.instance;
        await session.setActive(false);
      } catch (_) {}
    }
  }

  /// يحرر محرك Agora الأصلي بالكامل ويصفّر المتغير ليعاد بناؤه نظيفاً.
  /// يُستدعى عند انقطاع الاتصال أو تعثر القفل أو حدوث خطأ داخلي.
  Future<void> resetEngine() async {
    final engine = _engine;
    if (engine == null) return;
    // **قبل تصفير `_engine`:** التراجع يقرأ `_engine` ليوقف الالتقاط. ولو
    // صُفِّر أولاً لبقيت الخدمة الأمامية وحدها تُنظَّف، ويبقى `MediaProjection`
    // يلتقط بلا كائن يملكه — أي تسريب لا يُغلق إلا بإعادة تشغيل التطبيق.
    if (_phoneAudioSharing) {
      await _rollbackPhoneAudioSharing();
    }
    _engine = null;
    _acceptEvents = false;
    _inChannel = false;
    unawaited(_audioDevicesSub?.cancel());
    _audioDevicesSub = null;
    _headphonesConnected = false;
    if (_leaveCompleter != null && !_leaveCompleter!.isCompleted) {
      _leaveCompleter!.complete();
    }
    _leaveCompleter = null;
    _activeEventGeneration = ++_eventGeneration;
    _unregisterEventHandler(engine);
    _spatialLayout.clear();
    _remoteUids.clear();
    // المحرّك يُهدَم ⇒ لا التقاط ولا نشر. ولو بقيت الراية مرفوعة لتاهت خدمة
    // أمامية تُعلن نوع التقاط الشاشة بعد أن ضاع من التقط فعلاً.
    _phoneAudioSharing = false;
    _phoneAudioPermissionDenied = false;
    try {
      await engine.muteLocalAudioStream(true);
      await engine.enableLocalAudio(false);
    } catch (_) {}
    try {
      await engine.leaveChannel();
    } catch (_) {}
    try {
      await _spatialAudioEngine?.release();
      _spatialAudioEngine = null;
    } catch (_) {}
    try {
      await engine.release();
    } catch (_) {}
    try {
      final session = await AudioSession.instance;
      await session.setActive(false);
    } catch (_) {}
  }

  Future<void> dispose() async {
    // **كان العلم يُضبط `true` ولا يعود `false` أبداً.** فإذا أُعيد استعمال
    // النسخة نفسها بعد `dispose()`، تخرج `_initializeIfNeeded` صامتة من
    // `if (_isDisposing) return;` ويبقى `_engine == null`، فترمي كل محاولة
    // اتصال لاحقة `StateError('Voice engine failed to initialize')` — ولا شفاء
    // إلا بإعادة تشغيل التطبيق. والآن يُفرَّغ العلم في `finally` بعد تفريغ
    // المحرّك، فتعود الخدمة صالحة للاستعمال حتى لو رمى `resetEngine()`.
    _isDisposing = true;
    try {
      await resetEngine();
    } finally {
      _isDisposing = false;
    }
  }

  Future<void> _initializeIfNeeded(
    String appId, {
    VoiceQuality quality = VoiceQuality.high,
    bool spatialAudio = false,
  }) async {
    if (_engine != null) {
      // المحرّك مبنيّ مرة واحدة، فقد تُطلب جودة مختلفة بعد إعادته إلى الاستخدام.
      // نُطبّقها هنا بلا إعادة بناء المحرّك (إعادة البناء تُسقط المكالمة).
      await _applyVoiceQuality(quality, spatialAudio: spatialAudio);
      return;
    }
    if (_isDisposing) {
      return;
    }
    final engine = createAgoraRtcEngine();
    try {
      await engine.initialize(
        RtcEngineContext(
          appId: appId,
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
        ),
      );
      try {
        final session = await AudioSession.instance;
        await session.configure(const AudioSessionConfiguration.speech());
        await _syncHeadphoneRouteState(session);
        await _audioDevicesSub?.cancel();
        _audioDevicesSub = session.devicesChangedEventStream.listen((_) {
          unawaited(_refreshAudioDevicesAndRetune(session));
        });
      } catch (_) {}

      // ──────────────────────────────────────────────────────────────────
      // **قبل `enableAudio` إلزاماً.** نصّ توثيق الـSDK صريح: «You need to
      // call this method before joinChannel, enableAudio, and enableLocalAudio».
      //
      // **والقيمتان `true` دائماً لا بحسب الإعداد الحالي.** كان يُمرَّر
      // `stereoCapture: quality == VoiceQuality.maximum` و`spatialAudio`
      // الحالية، فإذا دخل المستخدم أول مكالمة بالإعداد الافتراضي ثم فعّل
      // «الصوت المكاني» أو جودة «أقصى» في مكالمة لاحقة، بقي المحرّك على مونو
      // **إلى الأبد**: `_engine` موجود فلا تُنادى هذه الدالة مرة أخرى، والنداء
      // من `_applyVoiceQuality` ممنوع لأنه بعد `enableAudio`. فيصير وعد
      // الستيريو وعداً لا يُنفَّذ في أغلب الجلسات.
      //
      // والثمن صفر: نداء واحد عند التهيئة، والـSDK يتجاهله على الأجهزة التي
      // لا تدعمه (وكل نداء في `try` مستقل).
      // ──────────────────────────────────────────────────────────────────
      await _applyStereoProcessing(
        engine,
        stereoCapture: true,
        spatialAudio: true,
      );

      await engine.enableAudio();

      try {
        final spatialAudioEngine = engine.getLocalSpatialAudioEngine();
        await spatialAudioEngine.initialize();
        // إعدادات البيئة لـ 3D
        await spatialAudioEngine.setAudioRecvRange(50.0);
        await spatialAudioEngine.setDistanceUnit(1.0);
        await spatialAudioEngine.updateSelfPosition(
          position: [0.0, 0.0, 0.0],
          axisForward: [
            0.0,
            0.0,
            1.0,
          ], // Z+ is forward in some systems, or 1,0,0
          axisRight: [1.0, 0.0, 0.0], // X+ is right
          axisUp: [0.0, 1.0, 0.0], // Y+ is up
        );
        _spatialAudioEngine = spatialAudioEngine;
      } catch (_) {}

      // ──────────────────────────────────────────────────────────────────
      // حماية قارئ الشاشة أولاً — **لا تتغيّر مع الجودة إطلاقاً**.
      //
      // نمط `chatroom` + ترميز الكلام يفعّلان `MODE_IN_COMMUNICATION` وإلغاء
      // الصدى العتادي (AEC)، فيمنعان ميكروفون الهاتف من التقاط صوت TalkBack
      // وأصوات النظام. هذه ليست «تحسين جودة» بل **شرط قابلية استخدام** لمن
      // يستعمل التطبيق بلا شاشة: لولاها عاد صدى قارئ الشاشة إلى المكالمة.
      //
      // لذلك تُفعَّل قبل التفرّع بحسب الجودة، ولا تُلمَس بعده.
      // ──────────────────────────────────────────────────────────────────
      await engine.setAudioProfile(
        profile: AudioProfileType.audioProfileSpeechStandard,
        scenario: AudioScenarioType.audioScenarioChatroom,
      );

      // ──────────────────────────────────────────────────────────────────
      // تثبيت صريح لمعالجة الإشارة: إلغاء الصدى، وتنقية الضوضاء، وضبط
      // المستوى. `setParameters` تمرّر JSON خاماً إلى الطبقة الأصلية،
      // ومفاتيحها **خاصة وغير موثّقة** — فلا يتحقق منها المترجم، والمفتاح
      // الخاطئ **يُتجاهل بصمت** (‎200 بلا أثر) وهو عطل صامت كلاسيكي.
      //
      // **النمط الصحيح `<وحدة>.<خاصية>` لا `enable.<وحدة>`.** تحقّقنا من ذلك
      // بعدّ المفاتيح داخل `libagora-rtc-sdk.so` (‎4.6.4‎): الفضاء يحمل 357
      // مفتاحاً، وفيها `che.audio.aec.enable` و`che.audio.ans.enable` و
      // `che.audio.agc.enable`، و**لا وجود** للصيغة المقلوبة السابقة
      // (`che.audio.enable.aec` ونظائرها) — أي أنها لم تكن تعمل إطلاقاً.
      //
      // **لماذا لا نضبط «شدة» المعالجة هنا؟** لأن المفاتيح الخاصة لا تُوثّق
      // مداها، وتخمين قيمة قد يُضعف الحماية بدل تقويتها بلا قدرة على القياس
      // على جهاز حقيقي. والشدة المصنّفة تُضبط في `setAINSMode` أعلاه.
      // ──────────────────────────────────────────────────────────────────
      try {
        await engine.setParameters('{"che.audio.aec.enable":true}');
        await engine.setParameters('{"che.audio.ans.enable":true}');
        await engine.setParameters('{"che.audio.agc.enable":true}');
        await engine.setParameters('{"rtc.enable_nasa2":true}');
      } catch (_) {}

      // تفعيل كاشف شدة الصوت والنشاط الصوتي التلقائي (VAD)
      try {
        await engine.enableAudioVolumeIndication(
          interval: 250,
          smooth: 3,
          reportVad: true,
        );
      } catch (_) {}
      if (_isDisposing) {
        await engine.release();
        return;
      }
      _engine = engine;
      // **بعد كل إعدادات الحماية** — رفع الجودة يُطبَّق أخيراً فلا يسبق AEC/NS/AGC.
      // الترتيب مقصود: أي استدعاء جودة قبل هذه النقطة قد يُعيد ضبط مسار الصوت
      // فيُلغي الحماية من التقاط قارئ الشاشة.
      await _applyVoiceQuality(quality, spatialAudio: spatialAudio);
    } catch (_) {
      await engine.release();
      rethrow;
    }
  }

  /// يُطبّق درجة الجودة المختارة **بعد** تثبيت حماية قارئ الشاشة.
  ///
  /// **ما يفعله رفع الجودة بالضبط (أرقام Agora الرسمية):**
  ///
  /// | الدرجة | البروفايل | العينات | القنوات | أقصى بت |
  /// |---|---|---|---|---|
  /// | [VoiceQuality.balanced] | كلام قياسي | ‎32 kHz‎ | مونو | ‎18 Kbps‎ |
  /// | [VoiceQuality.high] | موسيقي عالي | ‎48 kHz‎ | مونو | ‎96 Kbps‎ |
  /// | [VoiceQuality.maximum] | موسيقي عالي | ‎48 kHz‎ | **ستيريو** | ‎128 Kbps‎ |
  ///
  /// **لماذا `music` لا `speech` في الدرجتين الأعلى؟** لأن ترميز الكلام مصمَّم
  /// لتمرير الكلام بأقل بتات ممكنة، فيقصّ الترددات التي لا يحتاجها الفهم —
  /// وهذا هو نفسه سبب «الصوت المضغوط». الترميز الموسيقي يحفظ نطاقاً أوسع
  /// (‎48 kHz‎) فيسمع الصوت أغنى وأكثر طبيعية، كما في مكالمات المنصّات الكبرى.
  ///
  /// **ولا نلمس السيناريو ولا AEC/NS/AGC** — تبقى كما ضُبطت في
  /// [_initializeIfNeeded] بالضبط. هذه الدالة تُغيّر الترميز والبتات فقط.
  ///
  /// **كل استدعاء في `try` مستقل:** فقد لا يدعم جهاز أو إصدار SDK درجةً ما،
  /// وسقوط الستيريو لا يجوز أن يُسقط المكالمة نفسها. الفشل يُبقى على الأدنى
  /// القابل للتشغيل بدل أن يُصمت الصوت أو يمنع الانضمام.
  Future<void> _applyVoiceQuality(
    VoiceQuality quality, {
    bool spatialAudio = false,
  }) async {
    final engine = _engine;
    if (engine == null) return;

    // ٠. الصوت المكاني **قبل** البروفايل: مستقلّ عنه تماماً، فلا يجوز أن
    //    يُسقطه فشل ضبط البروفايل (فذاك يُنهي الدالة بالعودة المبكرة أدناه).
    await _applySpatialAudio(engine, spatialAudio);

    final plan = buildAgoraMicCapturePlan(
      quality: quality,
      headphonesConnected: _headphonesConnected,
      beautifierEnabled: _lastBeautifierEnabled,
    );

    // ١. البروفايل والسيناريو: مع السماعات نفتح GameStreaming غير المضغوط،
    // وعلى مكبر الهاتف نُبقي Chatroom دوماً لحماية TalkBack من الصدى.
    try {
      await engine.setAudioScenario(plan.scenario);
    } catch (_) {}

    try {
      await engine.setAudioProfile(
        profile: plan.profile,
        scenario: plan.scenario,
      );
    } catch (_) {
      // فشل ضبط البروفايل يُبقي المحرّك على ما ضُبط سابقاً —
      // أي نعود للوضع القديم لا إلى صوت مقطوع.
      return;
    }

    // ٢. ضبط AGC ومستوى كسب المايك ومعادل الترددات الدافئ.
    try {
      await engine.setParameters(
        '{"che.audio.agc.enable":${plan.agcEnabled}}',
      );
    } catch (_) {}

    try {
      await engine.adjustRecordingSignalVolume(plan.recordingSignalVolume);
    } catch (_) {}

    await _applyLocalMicEqualization(engine, plan.equalizationBands);

    // ٣. عزل الضوضاء بالذكاء الاصطناعي (AINS)
    try {
      await engine.setAINSMode(enabled: true, mode: plan.ainsMode);
    } catch (_) {
      try {
        await engine.setAINSMode(
          enabled: true,
          mode: AudioAinsMode.ainsModeBalanced,
        );
      } catch (_) {}
    }
  }

  Future<void> _applyLocalMicEqualization(
    RtcEngine engine,
    Map<AudioEqualizationBandFrequency, int> bands,
  ) async {
    for (final entry in bands.entries) {
      try {
        await engine.setLocalVoiceEqualization(
          bandFrequency: entry.key,
          bandGain: entry.value,
        );
      } catch (_) {}
    }
  }

  Future<bool> _syncHeadphoneRouteState(AudioSession session) async {
    try {
      final devices = await session.getDevices();
      final next = devices.any((d) => isHeadphoneAudioDeviceType(d.type));
      final changed = next != _headphonesConnected;
      _headphonesConnected = next;
      return changed;
    } catch (_) {
      return false;
    }
  }

  Future<void> _refreshAudioDevicesAndRetune(AudioSession session) async {
    if (_isDisposing || _engine == null) return;
    final changed = await _syncHeadphoneRouteState(session);
    if (!changed || _isDisposing || _engine == null) return;
    await _applyVoiceQuality(_lastQuality, spatialAudio: _lastSpatialAudio);
    if (_lastBeautifierEnabled) {
      await updateVoiceBeautifier(true);
    }
  }

  /// يفعّل معالجة الستيريو **قبل `enableAudio`** — وهذا شرط التوثيق لا اختيار.
  ///
  /// **حالتان مختلفتان تجتمعان في استدعاء واحد:**
  ///  • [stereoCapture]: أن يرسل مايكك قناتين — خاصية درجة «أقصى».
  ///  • [spatialAudio]: أن يصل صوت البعيد قناتين ليوجد فرق يمين/يسار.
  ///
  /// **ولماذا لا يكفي الصوت المكاني وحده؟** لأن `enableSoundPositionIndication`
  /// هي المسؤولة الفعلية عن ستيريو البعيد، وهذا الاستدعاء يخصّ المعالجة
  /// والالتقاط. نطلبه مع المكاني احتياطاً لتفاوت الأجهزة، لا اعتماداً عليه.
  ///
  /// **كل استدعاء في `try` مستقل:** جهاز أو إصدار لا يدعم الستيريو يجب أن
  /// يبقى على مونو عامل بدل أن يُصمت أو يمنع الانضمام.
  Future<void> _applyStereoProcessing(
    RtcEngine engine, {
    required bool stereoCapture,
    required bool spatialAudio,
  }) async {
    if (!stereoCapture && !spatialAudio) return;
    try {
      await engine.setAdvancedAudioOptions(
        options: const AdvancedAudioOptions(
          // 2 = AudioProcessingChannels.audioProcessingStereo
          // (SDK يريد عدداً صحيحاً هنا لا enum — لا يوجد نوع مُسمّى في Dart)
          audioProcessingChannels: 2,
        ),
      );
    } catch (_) {
      // الأجهزة/الإصدارات التي لا تدعمه تبقى على المونو بجودة الجوهر نفسها.
    }
  }

  /// يفعّل أو يُطفئ توزيع جهات أصوات المتحدثين.
  ///
  /// **الترتيب إلزامي:** `enableSoundPositionIndication` يجب أن تُنادى
  /// **قبل** الانضمام («make sure to call this method before joining the
  /// channel»)، وهذا ما يتحقّق لأن `_initializeIfNeeded` تُنادى قبل
  /// `joinChannel` في [join]. أما تغيير الخيار في **أثناء** مكالمة جارية فقد
  /// لا يُطبَّق حتى إعادة الاتصال التالية — وهو قيد الـSDK نفسه لا قيدنا،
  /// ولذلك تُقرأ القيمة لحظة الاتصال (كما تُقرأ الجودة).
  ///
  /// **وعند الإطفاء نفرّغ الجدول:** لئلا يرث متحدثٌ جديد جهةَ من سبقه عند
  /// إعادة التفعيل، وتظل الجهات نظيفة من أول لحظة.
  Future<void> _applySpatialAudio(RtcEngine engine, bool enabled) async {
    _spatialAudioEnabled = enabled;
    if (!enabled) {
      if (_spatialAudioEngine != null) {
        for (final uid in _remoteUids.toList()) {
          try {
            await _spatialAudioEngine!.removeRemotePosition(uid);
          } catch (_) {}
        }
        await _spatialAudioEngine!.clearRemotePositions();
      }
      _spatialLayout.clear();
      return;
    }

    // أعد إسناد من هم في الغرفة فعلاً.
    await _reapplySpatialPositions(engine);
  }

  /// يُسند موضعاً 3D للمتحدث البعيد ويمرّره إلى المحرّك.
  Future<void> _placeRemoteSpeaker(RtcEngine engine, int uid) async {
    final pos = _spatialLayout.assign(uid);
    // `null` تعني أن المقاعد (30) امتلأت، يبقى المتحدث بدون تأثير.
    if (pos == null) return;

    if (_spatialAudioEngine != null) {
      try {
        await _spatialAudioEngine!.updateRemotePosition(
          uid: uid,
          posInfo: RemoteVoicePositionInfo(
            position: pos,
            forward: [0.0, 0.0, 1.0], // توجيه صوت المتحدث للأمام
          ),
        );
      } catch (_) {
        // فشل موضع واحد لا يُفقد البقية جهاتهم.
      }
    }
  }

  Future<void> _reapplySpatialPositions(RtcEngine engine) async {
    if (!_spatialAudioEnabled) return;
    for (final uid in _remoteUids.toList()) {
      await _placeRemoteSpeaker(engine, uid);
    }
  }

  void _registerEventHandler(RtcEngine engine) {
    if (_eventHandler != null) {
      _activeEventGeneration = ++_eventGeneration;
      return;
    }
    final generation = ++_eventGeneration;
    _activeEventGeneration = generation;
    final handler = RtcEngineEventHandler(
      onJoinChannelSuccess: (_, _) {
        _inChannel = true;
        _emit(generation, const AgoraVoiceSignal.joined());
      },
      onLeaveChannel: (_, _) {
        _inChannel = false;
        if (_leaveCompleter != null && !_leaveCompleter!.isCompleted) {
          _leaveCompleter!.complete();
        }
      },
      onError: (err, message) {
        if (err == ErrorCodeType.errTokenExpired ||
            err == ErrorCodeType.errInvalidToken) {
          _emit(generation, const AgoraVoiceSignal.tokenRefreshRequired());
          return;
        }
        // خطأ errJoinChannelRejected قد يحدث مؤقتاً عند تداخل سريع مع leave؛ نُبلغ المتحكم لإعادة الضبط والمحاولة بدل التعليق.
        if (err == ErrorCodeType.errJoinChannelRejected) {
          _emit(generation, const AgoraVoiceSignal.joinRejected());
          return;
        }
        // نتجاهل الأخطاء الشبكية المؤقتة التي يتولى Agora معالجتها تلقائياً
        final isFatal = err == ErrorCodeType.errInvalidAppId;
        if (isFatal) {
          _emit(generation, AgoraVoiceSignal.failed(message));
        }
      },
      // **نتيجة إذن التقاط الشاشة لا تُعرَف من قيمة إرجاع `startScreenCapture`.**
      // أندرويد يفتح نشاط موافقة نظامياً **ويعود النداء فوراً** قبل أن يجيب
      // المستخدم (الدليل: استثناء SDK يقع في `onActivityResult` لا في النداء).
      // فالنجاح لا يُعلن إلا بنداء الإذن، ولا يُنفى إلا بنداء الرفض.
      onPermissionGranted: (permissionType) {
        if (permissionType != PermissionType.screenCapture) return;
        _phoneAudioPermissionDenied = false;
      },
      // **إذن الالتقاط يُبلَّغ عنه صراحةً.** على أندرويد، إن لم يمنح المستخدم
      // إذن تسجيل الشاشة، يُبلّغ SDK عن `onPermissionError(2)`. وبلا معالجته
      // كان الحوار يقول «تم تفعيل مشاركة الصوت» ولا يُلتقط شيء: نجاح كاذب على
      // مستخدم كفيف يظنّ بعدها أن الخلل في سمعه.
      //
      // **ولا يقتصر الأمر على الحوار المفتوح:** الرفض قد يصل بعد أن يُغلق
      // الحوار، ولذلك تُصلَّح الحالة هنا أيضاً — يُلغى النشر، ويُوقف الالتقاط،
      // وتُعاد الخدمة الأمامية إلى نوعها الصوتي، وتُبثّ إشارة يراها الواجهة.
      onPermissionError: (permissionType) {
        if (permissionType != PermissionType.screenCapture) return;
        _phoneAudioPermissionDenied = true;
        unawaited(_rollbackPhoneAudioSharing());
        _emit(generation, const AgoraVoiceSignal.phoneAudioPermissionDenied());
      },
      onNetworkQuality: (_, remoteUid, txQuality, rxQuality) {
        if (remoteUid == 0) {
          _emit(
            generation,
            AgoraVoiceSignal.networkQuality(
              _qualityLabel(_leastReliable(txQuality, rxQuality)),
              isConnectionLost: false,
            ),
          );
        }
      },
      onConnectionStateChanged: (_, state, _) {
        final lost =
            state == ConnectionStateType.connectionStateReconnecting ||
            state == ConnectionStateType.connectionStateFailed;
        _emit(
          generation,
          AgoraVoiceSignal.networkQuality(switch (state) {
            ConnectionStateType.connectionStateConnected => 'متصلة',
            ConnectionStateType.connectionStateReconnecting =>
              'جار استعادة الاتصال',
            ConnectionStateType.connectionStateFailed => 'فشل الاتصال',
            ConnectionStateType.connectionStateConnecting => 'جار الاتصال',
            ConnectionStateType.connectionStateDisconnected => 'غير متصلة',
          }, isConnectionLost: lost),
        );
      },
      onRemoteAudioStats: (_, stats) {
        final delay = stats.networkTransportDelay;
        if (delay != null && delay >= 0) {
          _emit(generation, AgoraVoiceSignal.audioLatency(delay));
        }
      },
      onTokenPrivilegeWillExpire: (_, _) =>
          _emit(generation, const AgoraVoiceSignal.tokenRefreshRequired()),
      onRequestToken: (_) =>
          _emit(generation, const AgoraVoiceSignal.tokenRefreshRequired()),
      onAudioVolumeIndication: (_, speakers, speakerNumber, totalVolume) {
        final activeUids = <int>{};
        final levels = <int, double>{};
        var localSpeaking = false;
        var localLevel = 0.0;
        for (final speaker in speakers) {
          final uid = speaker.uid ?? 0;
          final volume = speaker.volume ?? 0;
          final vad = speaker.vad ?? 0;
          final level = normalizeAudioLevel(volume);
          if (uid == 0) {
            // العتبة الثنائية كما كانت بالحرف — `isLocalSpeaking` يغذّي
            // مؤقتات الخمول، فتغييرها تغيير سلوكي لا بصري.
            if (vad == 1 || volume > kAgoraSpeakingVolumeThreshold) {
              localSpeaking = true;
            }
            localLevel = level;
          } else {
            if (volume > kAgoraSpeakingVolumeThreshold) {
              activeUids.add(uid);
            }
            // نُبلّغ بالشدّة لكل من أرسل Agora عنه قراءة، حتى من نزل تحت
            // العتبة: هذا ما يسمح للحلقة أن تخفت بدل أن تنقطع فجأة.
            levels[uid] = level;
          }
        }
        _emit(
          generation,
          AgoraVoiceSignal.volumeIndication(
            speakingUids: activeUids,
            isLocalSpeaking: localSpeaking,
            speakingLevels: levels,
            localLevel: localLevel,
          ),
        );
      },
      onUserMuteAudio: (_, remoteUid, muted) {
        _emit(
          generation,
          AgoraVoiceSignal.userMuteAudio(remoteUid: remoteUid, muted: muted),
        );
      },
      onRemoteAudioStateChanged: (_, remoteUid, state, reason, _) {
        if (reason == RemoteAudioStateReason.remoteAudioReasonRemoteMuted) {
          _emit(
            generation,
            AgoraVoiceSignal.userMuteAudio(remoteUid: remoteUid, muted: true),
          );
        } else if (reason ==
                RemoteAudioStateReason.remoteAudioReasonRemoteUnmuted ||
            state == RemoteAudioState.remoteAudioStateDecoding) {
          _emit(
            generation,
            AgoraVoiceSignal.userMuteAudio(remoteUid: remoteUid, muted: false),
          );
        }
      },
      onUserJoined: (_, remoteUid, _) {
        // **نتذكّر الحضور لا الحدث.** حدث الانضمام يقع مرة واحدة، لكن تفعيل
        // الصوت المكاني قد يقع بعدها في مكالمة جارية، ولا سبيل لمعرفة من في
        // الغرفة إلا من هذه المجموعة (تُقرأ في `_reapplySpatialPositions`).
        _remoteUids.add(remoteUid);
        final engine = _engine;
        if (engine != null && _spatialAudioEnabled) {
          // لا ننتظر: هذا معالج حدث متزامن، وتعطيله يُؤخّر بقية الأحداث.
          unawaited(_placeRemoteSpeaker(engine, remoteUid));
        }
        // **ويُعاد كتمه إن كان مكتوماً.** المحرك يُبنى من جديد عند إعادة
        // الانضمام فيُنسى خفض الصوت، فيسمع صاحب الجهاز عضواً قال إنه كتمه —
        // والعطل صامت تماماً: لا خطأ ولا رسالة، صوت يعود فحسب. ولا يمكن
        // إعادة التطبيق إلا هنا، لأن هذا أول موضع نعرف فيه أن العضو حضر.
        unawaited(_reapplyPersonalMuteFor(remoteUid));
      },
      onUserOffline: (_, remoteUid, _) {
        _remoteUids.remove(remoteUid);
        // تحرير الجهة واجب: بلا تحرير يظل الموضع محجوزاً لمتحدث غادر،
        // فيُحرم كل من يدخل بعده من أي جهة وتظل الغرفة تبدو ممتلئة.
        _spatialLayout.release(remoteUid);
        _emit(
          generation,
          AgoraVoiceSignal.userMuteAudio(remoteUid: remoteUid, muted: false),
        );
      },
    );
    engine.registerEventHandler(handler);
    _eventHandler = handler;
  }

  void _unregisterEventHandler(RtcEngine engine) {
    final handler = _eventHandler;
    if (handler == null) return;
    engine.unregisterEventHandler(handler);
    _eventHandler = null;
  }

  /// تفعيل أو إيقاف مشاركة صوت الهاتف الداخلي (Screen Capture Audio).
  ///
  /// **ويُرجع نجاح العملية أو فشلها — لا يُبتلع الخطأ.** كان `catch` فارغاً
  /// فمن نادانا يظنّ أن المشاركة بدأت، فيُعلن للمستخدم الكفيف نجاحاً كاذباً
  /// وهو لا يسمع شيئاً — وهذا أسوأ من الصمت: الصمت يدفعه إلى إعادة المحاولة،
  /// والنجاح الكاذب يجعله يظنّ الخلل في سمعه أو في هاتف الطرف الآخر.
  ///
  /// **وثلاثة أشياء كانت غائبة، وكل واحد منها يكفي وحده لإسكات الميزة:**
  ///
  /// ١. **خدمة أمامية من نوع `mediaProjection` قبل الالتقاط.** أندرويد ١٤+
  ///    يرمي في اللحظة التي يوافق فيها المستخدم
  ///    `SecurityException: Media projections require a foreground service of
  ///    type ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION` من داخل
  ///    `MediaProjectionManager.getMediaProjection()` — أي **بعد** أن يعود
  ///    `startScreenCapture` ناجحاً. والاستثناء يقع في خيط نشاط SDK لا في خيط
  ///    Dart، فيسقط التطبيق بلا رسالة مفهومة. ولذلك يُشترط نجاح الخدمة **قبل**
  ///    الالتقاط، والفشل هنا فشل صريح لا متابعة.
  ///
  /// ٢. **نشر صوت الالتقاط في القناة** (`publishScreenCaptureAudio`). توثيق
  ///    SDK صريح: بعد ضبط `captureAudio` يجب نداء `updateChannelMediaOptions`
  ///    ب`publishScreenCaptureAudio: true`. وبلا هذا يُلتقط الصوت على الجهاز
  ///    **ولا يصل إلى الغرفة أبداً** — صمت تام مع أن كل شيء يبدو ناجحاً.
  ///
  /// ٣. **مستوى الالتقاط** (`captureSignalVolume`) — وإلا فالشريط زينة.
  ///
  /// **وما لا يزال مشروطاً (مقيس لا مُفترض):** نتيجة الإذن لا تُعرَف من قيمة
  /// الإرجاع، لأن `startScreenCapture` يعود قبل أن يجيب المستخدم. فإن رفض
  /// المستخدم بعد ذلك وصل الرفض عبر `onPermissionError` → تُصلَّح الحالة
  /// وتُبثّ إشارة، ولا يبقى نجاح كاذب قائماً.
  ///
  /// **ويُرجع الفشل في الإيقاف أيضاً** — لا في البدء وحده. وفشل الإيقاف أخطر
  /// الاثنين: المستخدم يظنّ أن صوت هاتفه لم يعد في الغرفة وهو لا يزال فيها.
  Future<bool> togglePhoneAudioSharing(bool enable, {int volume = 100}) async {
    final engine = _engine;
    if (engine == null) return false;
    _phoneAudioVolume = volume.clamp(0, 100);

    if (!enable) {
      // إلغاء النشر أولاً: قد يُلتقط الصوت لحظةً بعد إيقاف الالتقاط، ولا يجوز
      // أن يصل شيء بعد أن يظنّ المستخدم أنه أوقف المشاركة.
      try {
        await engine.updateChannelMediaOptions(
          const ChannelMediaOptions(
            publishMicrophoneTrack: true,
            publishScreenCaptureAudio: false,
            autoSubscribeAudio: true,
          ),
        );
        await engine.stopScreenCapture();
      } catch (_) {
        // **ولا يُبتلع الفشل هنا بالذات.** من أوقف المشاركة ينتظر أن يعود
        // صوت هاتفه خاصاً، فأخطر ما يُقال له «تم الإيقاف» وهو لم يُوقف: صوته
        // يبقى في الغرفة وهو يظنّ أنه حجبه. والراية تبقى مرفوعة كي يعيد
        // المحاولة، ولا تُعاد الخدمة إلى نوعها الصوتي على أساس إيقاف لم يقع.
        return false;
      }
      _phoneAudioSharing = false;
      _phoneAudioPermissionDenied = false;
      await VoiceForegroundService.stopPhoneAudioSharing();
      return true;
    }

    _phoneAudioPermissionDenied = false;

    // ١) الخدمة الأمامية للمحادثة لضمان استمرار عمل التطبيق في الخلفية.
    await VoiceForegroundService.startPhoneAudioSharing(
      language: _foregroundLanguage,
    );

    try {
      // ٢) بدء التقاط صوت الهاتف الداخلي عبر Agora — هذا يفتح نافذة إذن
      // MediaProjection الرسمية لنظام أندرويد للسماح بالالتقاط.
      await engine.startScreenCapture(
        ScreenCaptureParameters2(
          captureAudio: true,
          captureVideo: false,
          audioParams: ScreenAudioParameters(
            captureSignalVolume: _phoneAudioVolume,
          ),
        ),
      );
      // ٣) النشر في القناة — بدونه لا يسمع أحد شيئاً.
      await engine.updateChannelMediaOptions(
        const ChannelMediaOptions(
          publishMicrophoneTrack: true,
          publishScreenCaptureAudio: true,
          autoSubscribeAudio: true,
        ),
      );
      _phoneAudioSharing = true;
      return true;
    } catch (_) {
      // لا `catch` فارغ: الفشل يُبلَّغ لمن نادانا ليعرضه للمستخدم.
      await _rollbackPhoneAudioSharing();
      return false;
    }
  }

  /// تحديث مستوى صوت الهاتف الداخلي أثناء المشاركة.
  ///
  /// **وهي الآن تنفّذ شيئاً فعلاً.** كان جسمها فارغاً بتعليق «غير مدعوم في هذه
  /// النسخة» — وهو **غير صحيح**: `ScreenCaptureParameters2.audioParams`
  /// يحمل `captureSignalVolume` (‎0–100‎)، و`updateScreenCapture` يحدّث معاملات
  /// الالتقاط الجارية. فالمنزلق كان يعرض ويُنطق **ولا يغيّر شيئاً**.
  ///
  /// **والنتيجة تُقاس:** تُرجع `false` إن لم يقع التغيير، فيعرض الحوار السبب
  /// بدل أن يترك المستخدم يحرّك شريطاً أصمّ.
  Future<bool> updatePhoneAudioVolume(int volume) async {
    final engine = _engine;
    if (engine == null) return false;
    _phoneAudioVolume = volume.clamp(0, 100);
    // لا التقاط قائم ⇒ لا شيء يُحدَّث الآن؛ القيمة محفوظة وستُطبَّق عند البدء.
    if (!_phoneAudioSharing) return true;
    try {
      await engine.updateScreenCapture(
        ScreenCaptureParameters2(
          captureAudio: true,
          captureVideo: false,
          audioParams: ScreenAudioParameters(
            captureSignalVolume: _phoneAudioVolume,
          ),
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// يُلغي كل أثر لمشاركة صوت الهاتف: النشر، والالتقاط، ونوع الخدمة.
  ///
  /// **وتُنادى من ثلاثة مواضع:** فشل البدء، ورفض الإذن **بعد** أن عاد البدء
  /// ناجحاً، وإيقاف المشاركة. وكل موضع منها لا يجوز أن يترك أثراً جزئياً:
  /// خدمة تُعلن التقاط شاشة بلا التقاط، أو صوت منشوراً بعد إيقاف ظنّه المستخدم.
  Future<void> _rollbackPhoneAudioSharing() async {
    final engine = _engine;
    _phoneAudioSharing = false;
    if (engine != null) {
      try {
        await engine.updateChannelMediaOptions(
          const ChannelMediaOptions(
            publishMicrophoneTrack: true,
            publishScreenCaptureAudio: false,
            autoSubscribeAudio: true,
          ),
        );
        await engine.stopScreenCapture();
      } catch (_) {
        // التصفير أعلاه وقع بالفعل، وإعادة الخدمة إلى نوعها الصوتي أدناه
        // تُكمل التنظيف — فلا يبقى أثر جزئي حتى لو فشل نداء المحرّك.
      }
    }
    await VoiceForegroundService.stopPhoneAudioSharing();
  }

  void _emit(int generation, AgoraVoiceSignal signal) {
    if (_acceptEvents && generation == _activeEventGeneration) {
      _onSignal(signal);
    }
  }

  QualityType _leastReliable(QualityType first, QualityType second) =>
      first.index >= second.index ? first : second;

  String _qualityLabel(QualityType quality) => switch (quality) {
    QualityType.qualityExcellent => 'ممتازة',
    QualityType.qualityGood => 'جيدة',
    QualityType.qualityPoor => 'متوسطة',
    QualityType.qualityBad || QualityType.qualityVbad => 'ضعيفة',
    QualityType.qualityDown => 'منقطعة',
    QualityType.qualityDetecting => 'جار القياس',
    QualityType.qualityUnknown ||
    QualityType.qualityUnsupported => 'غير معروفة',
  };
}
