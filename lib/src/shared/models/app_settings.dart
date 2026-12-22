/// مظهر التطبيق.
///
/// [highContrast] ليس «وضعاً داكناً أقوى» بل نظاماً ثالثاً له غرضه: شريحة
/// من ضعاف البصر لا تكفيها نسبة ‎4.5:1‎ (معيار AA) وتحتاج ‎7:1‎ (معيار AAA).
/// لذلك لا يُقاس بالجمال بل بالفصل: أسود صافٍ، أبيض صافٍ، وحدود مرئية.
enum AppAppearance { dark, light, highContrast }

enum AppLanguage { arabic, english, french, spanish }

/// جودة الصوت في الدردشة الصوتية.
///
/// **لماذا مستوى اختياري لا قيمة واحدة؟** لأن رفع الجودة **مقايضة** لا مكسب
/// صافٍ: صوت أوضح ⇄ بيانات أكثر وحساسية أكبر لضعف الشبكة. والاختيار الصحيح
/// يختلف بحسب شبكة اللاعب — وهذا ما لا يعرفه الكود. لذلك نعطي اللاعب ثلاث
/// درجات بمعانٍ مفهومة، لا أرقام تقنية.
///
/// **الحماية ثابتة في كل الدرجات.** إعدادات إلغاء الصدى وإزالة الضوضاء التي
/// تمنع ميكروفون الهاتف من التقاط صوت قارئ الشاشة TalkBack **لا تتغيّر مع
/// الجودة إطلاقاً** — تُضبط قبل نقطة التفرّع ولا تعتمد على هذه القيمة. وإلا
/// صار رفع الجودة يُفقد اللاعب الكفيف قدرته على استخدام التطبيق أصلاً.
enum VoiceQuality {
  /// الافتراضي: أنسب للشبكات الضعيفة وأقل استهلاكاً للبيانات.
  ///
  /// مونو · 32 kHz · كلام قياسي (‎18 Kbps‎). وهذه هي القيمة القديمة حرفياً،
  /// فيبقى سلوك من لم يغيّر الإعداد كما كان بلا أي انحدار.
  balanced,

  /// صوت بشري واضح جداً — توازن بين الحدّة وثبات الاتصال.
  ///
  /// مونو · 48 kHz · موسيقي عالي (‎96 Kbps‎). يعمل جيداً على شبكة متوسطة
  /// (‎4G/واي‑فاي منزلي) بلا تقطّع ملحوظ.
  high,

  /// أعلى جودة ممكنة — صوت غني ومفصّل، وتحتاج شبكة قوية.
  ///
  /// ستيريو · 48 kHz · موسيقي عالي (‎128 Kbps‎). الفرق مسموع بوضوح، لكن على
  /// شبكة ضعيفة قد تتقطّع المكالمة.
  maximum,
}

/// أنواع المؤثرات الصوتية الطبيعية في الخلفية.
enum AmbientSoundType {
  /// صوت نار وحطب للاسترخاء والراحة
  campfire,

  /// صوت مطر هادئ
  rain,

  /// صوت غابة هادئة في الليل مع أصوات الحشرات
  forest,

  /// صوت قرية هادئة في النهار مع تغريد الطيور
  ///
  /// **ولماذا نوع مستقلّ ولا يُدمج مع [forest]؟** لأن الاثنين يخدمان لحظتين
  /// مختلفتين من اليوم: [forest] ليلٌ بحشرات، وهذا نهارٌ بطيور. ومن يريد
  /// أحدهما لا يريد الآخر، فالدمج كان سيُخفي نصف الخيار. و`name` هنا هو ما
  /// يُكتب في `SharedPreferences` — فتغييره يكسر الإعدادات المحفوظة؛ لو أُريد
  /// لاحقاً إعادة تسمية، فيلزم مفتاح ترحيل لا مجرّد تغيير الاسم.
  village,
}

class AppSettings {
  const AppSettings({
    required this.gameVolume,
    required this.voiceVolume,
    required this.systemVolume,
    required this.autoEnableMicrophone,
    required this.showLeaveWarning,
    required this.allowBackgroundWork,
    required this.allowPushNotifications,
    required this.isListenerMode,
    required this.spokenGameAnnouncements,
    required this.spokenSpeakerAnnouncements,
    required this.appearance,
    required this.language,
    required this.voiceQuality,
    required this.spatialAudio,
    required this.ambientSoundEnabled,
    required this.ambientSoundType,
    required this.ambientSoundVolume,
    required this.ambientSoundAppWide,
    required this.voiceBeautifierEnabled,
  });

  const AppSettings.defaults()
      : gameVolume = 80,
        voiceVolume = 80,
        systemVolume = 80,
        autoEnableMicrophone = true,
        showLeaveWarning = true,
        allowBackgroundWork = false,
        allowPushNotifications = false,
        isListenerMode = false,
        spokenGameAnnouncements = false,
        spokenSpeakerAnnouncements = false,
        appearance = AppAppearance.dark,
        language = AppLanguage.arabic,
        voiceQuality = VoiceQuality.high,
        spatialAudio = false,
        ambientSoundEnabled = false,
        ambientSoundType = AmbientSoundType.rain,
        ambientSoundVolume = 15,
        ambientSoundAppWide = false,
        voiceBeautifierEnabled = false;

  final int gameVolume;
  final int voiceVolume;

  /// **مستوى أصوات النظام والتنبيهات: ما يسمعه اللاعب من المنصّة نفسها.**
  ///
  /// ويشمل كل ما ليس صوت لعبة: نغمات فقدان الاتصال واستعادته، وطرق الباب
  /// وفتحه، وفتح المايك وإغلاقه، ودخول الأعضاء وخروجهم، والرسائل، والصيانة.
  ///
  /// **ولماذا مستوى ثالث بدل أن تركب «مستوى صوت المحادثات»؟** لأنّ منزلق
  /// المحادثات كان يحكم **أمرين لا علاقة بينهما**: صوت الآخرين، وكل أصوات
  /// الواجهة. فمن أسكته ليُسكت ضجيج غرفة مزدحمة **أسكت معه نغمة فقدان اتصاله
  /// نفسه** — وهي أهمّ نغمة في التطبيق، وتصل في اللحظة التي لا يستطيع فيها
  /// قراءة الشاشة. فصار الصوت المسموع ثلاث درجات مستقلّة: الآخرون، واللعبة،
  /// والمنصّة.
  final int systemVolume;

  final bool autoEnableMicrophone;
  final bool showLeaveWarning;
  final bool allowBackgroundWork;
  final bool allowPushNotifications;
  final bool isListenerMode;

  /// ينطق رسائل اللعب الحرجة (فقد الاتصال، صد خاطئ، النتيجة) عبر محرّك النطق
  /// في النظام.
  ///
  /// **مُعطَّل افتراضياً.** كرة الهدف لعبة صوتية أولاً، ومؤثرات اتجاه الكرة هي
  /// واجهتها الفعلية؛ أي صوت كلام يعلو عليها يشوّش على اللاعب ويزيد زمن
  /// الاستجابة. يبقى الخيار متاحاً لمن يريده من الإعدادات.
  final bool spokenGameAnnouncements;

  /// ينطق اسم من أخذ الكلام في الدردشة الصوتية.
  ///
  /// **مُعطَّل افتراضياً.** الإعلان عن كل متحدث في غرفة مزدحمة يغطّي على
  /// الصوت نفسه، وهو أسوأ من عدم الإعلان. من يفعّله يحصل على إعلان واحد
  /// عند انتقال الكلمة بعد صمت (لا عند كل تغيّر) وفق السياسة في
  /// `SpeakingAnnouncementPolicy`.
  final bool spokenSpeakerAnnouncements;

  final AppAppearance appearance;
  final AppLanguage language;

  /// جودة الدردشة الصوتية. الافتراضي [VoiceQuality.high] (‎96 Kbps‎) — أعلى
  /// من القديم (‎18 Kbps‎) بفارق مسموع، ومع ذلك يعمل على شبكة متوسطة.
  final VoiceQuality voiceQuality;

  /// الصوت المكاني: يسمع كل متحدث من جهة مختلفة فيعرف من تكلّم بالاتجاه.
  ///
  /// **مُعطَّل افتراضياً.** ليس لأنه أقل قيمة — بل لأنه **يحتاج سماعات**
  /// ليُسمع أثره: على مكبّر هاتف واحد تخرج القناتان من نفس الفتحة فيضيع
  /// الفرق بين اليمين واليسار. من يفعّله بلا سماعات لن يسمع تغيّراً ويظنّ
  /// الخيار معطوباً. فيبقى متاحاً لمن يطلبه صراحةً.
  ///
  /// **ولا يمسّ حماية قارئ الشاشة:** هذه ميزة **سماع** (اتجاه صوت البعيد)
  /// لا التقاط؛ ولا تلمس AEC/NS/AGC ولا الميكروفون إطلاقاً.
  final bool spatialAudio;

  /// المؤثرات الصوتية الطبيعية في الخلفية. مُعطلة افتراضياً.
  final bool ambientSoundEnabled;

  /// نوع المؤثر الصوتي المختار (نار، مطر، غابة).
  final AmbientSoundType ambientSoundType;

  /// مستوى صوت المؤثر الصوتي (من 0 إلى 100، افتراضي 15).
  final int ambientSoundVolume;

  /// تشغيل المؤثر الصوتي في كامل التطبيق أثناء التصفح وليس فقط داخل الغرف.
  final bool ambientSoundAppWide;

  /// تجميل الصوت (Voice Beautifier) - للمحادثات العادية لجعل الصوت نقياً وعميقاً.
  final bool voiceBeautifierEnabled;

  factory AppSettings.fromData(Map<String, dynamic> data) {
    int clampInt(dynamic v, int fallback, int min, int max) {
      int val;
      if (v is int) {
        val = v;
      } else if (v is num) {
        val = v.toInt();
      } else if (v is String) {
        val = int.tryParse(v) ?? fallback;
      } else {
        val = fallback;
      }
      if (val < min) {
        return min;
      }
      if (val > max) {
        return max;
      }
      return val;
    }

    bool parseBool(dynamic v, bool fallback) => v is bool ? v : fallback;

    final rawAppearance = data['appearance'] as String?;
    final appearance = AppAppearance.values.firstWhere((e) => e.name == rawAppearance, orElse: () => AppAppearance.dark);
    final rawLang = data['language'] as String?;
    final language = AppLanguage.values.firstWhere((e) => e.name == rawLang, orElse: () => AppLanguage.arabic);
    // غياب المفتاح (إعداد محفوظ قبل هذه الميزة) ⇒ الافتراضي الجديد، لا خطأ.
    final rawQuality = data['voiceQuality'] as String?;
    final voiceQuality = VoiceQuality.values.firstWhere(
      (e) => e.name == rawQuality,
      orElse: () => VoiceQuality.high,
    );
    final rawAmbientType = data['ambientSoundType'] as String?;
    final ambientSoundType = AmbientSoundType.values.firstWhere(
      (e) => e.name == rawAmbientType,
      orElse: () => AmbientSoundType.rain,
    );

    return AppSettings(
      gameVolume: clampInt(data['gameVolume'], 80, 0, 100),
      voiceVolume: clampInt(data['voiceVolume'], 80, 0, 100),
      // غياب المفتاح (إعداد محفوظ قبل هذا المستوى) ⇒ 80 كالافتراضي، لا صفر:
      // صفر يعني «أسكِت أصوات النظام»، وإسكاتها بسبب ترقية إعداد عطل.
      systemVolume: clampInt(data['systemVolume'], 80, 0, 100),
      autoEnableMicrophone: parseBool(data['autoEnableMicrophone'], true),
      showLeaveWarning: parseBool(data['showLeaveWarning'], true),
      allowBackgroundWork: parseBool(data['allowBackgroundWork'], false),
      allowPushNotifications: parseBool(data['allowPushNotifications'], false),
      isListenerMode: parseBool(data['isListenerMode'], false),
      spokenGameAnnouncements: parseBool(
        data['spokenGameAnnouncements'],
        false,
      ),
      spokenSpeakerAnnouncements: parseBool(
        data['spokenSpeakerAnnouncements'],
        false,
      ),
      appearance: appearance,
      language: language,
      voiceQuality: voiceQuality,
      // غياب المفتاح (إعداد محفوظ قبل هذه الميزة) ⇒ مُعطَّل، لا خطأ.
      spatialAudio: parseBool(data['spatialAudio'], false),
      ambientSoundEnabled: parseBool(data['ambientSoundEnabled'], false),
      ambientSoundType: ambientSoundType,
      ambientSoundVolume: clampInt(data['ambientSoundVolume'], 15, 0, 100),
      ambientSoundAppWide: parseBool(data['ambientSoundAppWide'], false),
      voiceBeautifierEnabled: parseBool(data['voiceBeautifierEnabled'], false),
    );
  }

  Map<String, dynamic> toData() => {
        'gameVolume': gameVolume.clamp(0, 100),
        'voiceVolume': voiceVolume.clamp(0, 100),
        'systemVolume': systemVolume.clamp(0, 100),
        'autoEnableMicrophone': autoEnableMicrophone,
        'showLeaveWarning': showLeaveWarning,
        'allowBackgroundWork': allowBackgroundWork,
        'allowPushNotifications': allowPushNotifications,
        'isListenerMode': isListenerMode,
        'spokenGameAnnouncements': spokenGameAnnouncements,
        'spokenSpeakerAnnouncements': spokenSpeakerAnnouncements,
        'appearance': appearance.name,
        'language': language.name,
        'voiceQuality': voiceQuality.name,
        'spatialAudio': spatialAudio,
        'ambientSoundEnabled': ambientSoundEnabled,
        'ambientSoundType': ambientSoundType.name,
        'ambientSoundVolume': ambientSoundVolume.clamp(0, 100),
        'ambientSoundAppWide': ambientSoundAppWide,
        'voiceBeautifierEnabled': voiceBeautifierEnabled,
      };

  AppSettings copyWith({
    int? gameVolume,
    int? voiceVolume,
    int? systemVolume,
    bool? autoEnableMicrophone,
    bool? showLeaveWarning,
    bool? allowBackgroundWork,
    bool? allowPushNotifications,
    bool? isListenerMode,
    bool? spokenGameAnnouncements,
    bool? spokenSpeakerAnnouncements,
    AppAppearance? appearance,
    AppLanguage? language,
    VoiceQuality? voiceQuality,
    bool? spatialAudio,
    bool? ambientSoundEnabled,
    AmbientSoundType? ambientSoundType,
    int? ambientSoundVolume,
    bool? ambientSoundAppWide,
    bool? voiceBeautifierEnabled,
  }) {
    return AppSettings(
      gameVolume: gameVolume ?? this.gameVolume,
      voiceVolume: voiceVolume ?? this.voiceVolume,
      systemVolume: systemVolume ?? this.systemVolume,
      autoEnableMicrophone: autoEnableMicrophone ?? this.autoEnableMicrophone,
      showLeaveWarning: showLeaveWarning ?? this.showLeaveWarning,
      allowBackgroundWork: allowBackgroundWork ?? this.allowBackgroundWork,
      allowPushNotifications:
          allowPushNotifications ?? this.allowPushNotifications,
      isListenerMode: isListenerMode ?? this.isListenerMode,
      spokenGameAnnouncements:
          spokenGameAnnouncements ?? this.spokenGameAnnouncements,
      spokenSpeakerAnnouncements:
          spokenSpeakerAnnouncements ?? this.spokenSpeakerAnnouncements,
      appearance: appearance ?? this.appearance,
      language: language ?? this.language,
      voiceQuality: voiceQuality ?? this.voiceQuality,
      spatialAudio: spatialAudio ?? this.spatialAudio,
      ambientSoundEnabled: ambientSoundEnabled ?? this.ambientSoundEnabled,
      ambientSoundType: ambientSoundType ?? this.ambientSoundType,
      ambientSoundVolume: ambientSoundVolume ?? this.ambientSoundVolume,
      ambientSoundAppWide: ambientSoundAppWide ?? this.ambientSoundAppWide,
      voiceBeautifierEnabled: voiceBeautifierEnabled ?? this.voiceBeautifierEnabled,
    );
  }
}
