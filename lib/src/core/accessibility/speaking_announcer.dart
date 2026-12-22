/// سياسة الإعلان المسموع عن «من أخذ الكلام» في الدردشة الصوتية.
///
/// **المشكلة التي يحلّها هذا الملف.** حلقة «يتحدث الآن» المرئية تخدم المبصر
/// وحده؛ أما اللاعب الكفيف — وهو المستخدم الأساسي لهذه المنصة — فلا يرى
/// منها شيئاً. المعادل المسموع هو إعلان من أخذ الكلام. لكن الإعلان الساذج
/// («أحمد يتحدث») عند كل تغيّر في مجموعة المتحدثين يُنتج سيلاً لا يُحتمل:
/// في غرفة فيها خمسة يتحدثون بالتناوب يُنطق اسم أحدهم كل ثانية تقريباً،
/// فيغطّي الإعلانُ الصوتَ الذي يُفترض أنه يخدمه. وهذا أسوأ من عدم الإعلان.
///
/// **فالقيمة في السياسة لا في الإعلان.** القواعد الست:
///
/// 1. **لا إعلان في خضمّ حوار جارٍ.** نُعلن فقط عند **الانتقال من صمت إلى
///    كلام** — أي من أخذ الكلمة بعد أن كان الجميع صامتين. هذا هو الموضع
///    الوحيد الذي تنقل فيه المعلومة قيمة: «الكلمة صارت لفلان».
/// 2. **لا إعلان عن انقطاع الكلام.** لا «سكت فلان» ولا «صمت الجميع».
///    المستخدم يستنتج الصمت من غياب الصوت أصلاً، وإعلانه كان سيضاعف عدد
///    الإعلانات بلا إضافة أي معلومة.
/// 3. **زمن استقرار.** يجب أن يبقى الشخص مهيمناً على الصوت مدة
///    [settleDelay] قبل الإعلان عنه. يسقط بذلك الكحّة و«ممم» وضجيج اللحظة
///    الواحدة — وهي أكثر ما يُنتج إعلانات كاذبة.
/// 4. **المهيمن لا مجرّد المشارك.** عند تداخل أصوات نُعلن صاحب **أعلى
///    شدّة**، لأنه هو من يملك الكلمة فعلاً. هذا ممكن فقط لأن الشدّة تصل
///    الآن لكل متحدث (انظر `normalizeAudioLevel`) — فالسياسة تقف على
///    العمل الذي فتح مسار الشدّة.
/// 5. **مهلة دنيا بين إعلانين** ([minimumGapBetweenAnnouncements]) حتى لا
///    يتزاحم إعلانان عند تقلّب الشدّة صعوداً وهبوطاً.
/// 6. **لا إعلان عن المستخدم نفسه** — هو يعرف أنه يتكلم.
///
/// **الملف خالص عن قصد:** لا يعرف Flutter ولا Agora ولا الزمن الحقيقي —
/// الزمن يُمرَّر ككمّية [elapsed]. لذلك تُختبر كل حالة أعلاه بحالات محدّدة
/// تماماً بلا انتظار ولا مؤقتات هشّة.
library;

import 'package:flutter/foundation.dart';

/// يحوّل خرائط الشدّة إلى قرار إعلان واحد.
class SpeakingAnnouncementPolicy {
  SpeakingAnnouncementPolicy({
    this.settleDelay = const Duration(milliseconds: 650),
    this.minimumGapBetweenAnnouncements = const Duration(milliseconds: 2500),
  });

  /// أقل مدة يجب أن يبقى فيها المتحدث مهيمناً قبل الإعلان عنه.
  final Duration settleDelay;

  /// أقل فاصل بين إعلانين متتاليين.
  final Duration minimumGapBetweenAnnouncements;

  int? _dominantUid;
  Duration _dominantFor = Duration.zero;
  Duration _now = Duration.zero;
  Duration? _lastAnnouncementAt;

  /// هل كانت الكلمة حرّة (لا متحدث) قبل اللحظة الحالية؟
  bool _floorWasQuiet = true;

  /// من أُعلن عنه في هذه الجولة — حتى لا يُعاد الإعلان عنه وهو يواصل الكلام.
  int? _announcedUid;

  /// المتحدث المهيمن حالياً، أو `null` إن كان الجميع صامتين. للتشخيص والاختبار.
  @visibleForTesting
  int? get dominantUid => _dominantUid;

  /// يُصفّر كل الحالة. يُستدعى عند الخروج من الغرفة أو إطفاء الخيار،
  /// فإذا عاد المستخدم للغرفة أو أعاد تشغيل الخيار بدأ من حالة نظيفة.
  void reset() {
    _dominantUid = null;
    _dominantFor = Duration.zero;
    _now = Duration.zero;
    _lastAnnouncementAt = null;
    _floorWasQuiet = true;
    _announcedUid = null;
  }

  /// يتقدّم بالزمن [elapsed] ويُرجع معرّف Agora لمن يستحق الإعلان، أو `null`.
  ///
  /// [speakerLevels] خريطة «معرّف المتحدث ← شدّته» كما تصل من المتحكم،
  /// و[localUid] يُستثنى دائماً، و[enabled] عند `false` تُصفَّر الحالة
  /// ويُرجع `null` بلا استهلاك أي منطق.
  int? advance({
    required Duration elapsed,
    required Map<int, double> speakerLevels,
    int? localUid,
    bool enabled = true,
  }) {
    assert(elapsed >= Duration.zero, 'الزمن لا يعود إلى الوراء');
    _now += elapsed;

    if (!enabled) {
      reset();
      return null;
    }

    final candidates = <int, double>{};
    for (final entry in speakerLevels.entries) {
      if (entry.key == localUid) continue;
      if (entry.value <= 0) continue;
      candidates[entry.key] = entry.value;
    }

    if (candidates.isEmpty) {
      // صمت: الكلمة صارت حرّة، فأي متحدث تالٍ يستحق إعلاناً جديداً.
      _floorWasQuiet = true;
      _announcedUid = null;
      _dominantUid = null;
      _dominantFor = Duration.zero;
      return null;
    }

    // المهيمن = صاحب أعلى شدّة. عند التعادل يفوز الأصغر معرّفاً ليكون
    // القرار حتمياً ولا يعتمد على ترتيب الخريطة.
    int dominant = candidates.keys.first;
    var top = candidates[dominant]!;
    for (final entry in candidates.entries) {
      if (entry.value > top ||
          (entry.value == top && entry.key < dominant)) {
        dominant = entry.key;
        top = entry.value;
      }
    }

    if (_dominantUid != dominant) {
      _dominantUid = dominant;
      _dominantFor = Duration.zero;
    }
    _dominantFor += elapsed;

    if (_dominantFor < settleDelay) return null;
    if (!_floorWasQuiet) return null;
    if (_announcedUid == dominant) return null;

    final last = _lastAnnouncementAt;
    if (last != null && _now - last < minimumGapBetweenAnnouncements) {
      return null;
    }

    _lastAnnouncementAt = _now;
    _announcedUid = dominant;
    _floorWasQuiet = false;
    return dominant;
  }
}
