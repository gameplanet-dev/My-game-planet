import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../audio/audio_feedback_service.dart';

/// حالة القياس الحي بين الهاتف وخادم GamePlanet.
class ServerLatencyState {
  const ServerLatencyState({
    required this.isOnline,
    required this.isChecking,
    this.latencyMs,
    this.isWeak = false,
  });

  const ServerLatencyState.checking()
    : isOnline = false,
      isChecking = true,
      latencyMs = null,
      isWeak = false;

  const ServerLatencyState.offline()
    : isOnline = false,
      isChecking = false,
      latencyMs = null,
      isWeak = false;

  final bool isOnline;
  final bool isChecking;
  final int? latencyMs;
  final bool isWeak;
}

/// يقيس زمن الذهاب والعودة إلى خادم GamePlanet.
/// لا ينضم إلى Agora ولا يستخدم الميكروفون أو جلسة المستخدم.
final serverLatencyProvider =
    NotifierProvider<ServerLatencyMonitor, ServerLatencyState>(
      ServerLatencyMonitor.new,
    );

class ServerLatencyMonitor extends Notifier<ServerLatencyState> {
  ServerLatencyMonitor({http.Client? client}) : _customClient = client;

  final http.Client? _customClient;

  static const _tokenEndpoint = String.fromEnvironment(
    'AGORA_TOKEN_ENDPOINT',
    defaultValue: 'https://gameplanet-agora-token.oussamma6767.workers.dev/v1/agora/token',
  );

  /// **فاصل الفحص حين الاتصال سليم ومستقر: 60 ثانية.**
  ///
  /// كان الفحص كل 4 ثوانٍ ثم 30 ثانية بلا شرط؛ رفعه إلى 60 ثانية يقلل
  /// استهلاك طلبات `/health` إلى النصف في الجلسات الطويلة مع بقاء الاستجابة
  /// السريعة (4 ثوانٍ) عند أول فشل.
  static const healthyRefreshInterval = Duration(seconds: 60);

  /// **فاصل الفحص السريع (4 ثوانٍ) حين يُشتبه بمشكلة:** بعد أول فشل،
  /// أو أثناء التحقّق من التعافي حتى يثبت الاتصال أو يتراجع للفحص البطيء.
  static const recoveryRefreshInterval = Duration(seconds: 4);

  /// بعد إعلان/تكرار الانقطاع لفترة متواصلة، يتراجع الفحص السريع إلى 30 ثانية
  /// كي لا يُغرق جهاز بلا شبكة الخادم بطلبات كل 4 ثوانٍ طوال اليوم.
  static const offlineBackoffInterval = Duration(seconds: 30);

  /// عدد الإخفاقات المتتالية السريعة قبل الانتقال إلى [offlineBackoffInterval].
  static const int fastRecoveryAttemptsBeforeBackoff = 6;

  /// مهلة واقعية 6000 مللي ثانية تمنع إطلاق أخطاء مهلة زائفة عند بطء شبكة الجوال أو Jitter عابر.
  static const _requestTimeout = Duration(milliseconds: 6000);

  /// عتبة البينغ السليم: ما دام زمن الاستجابة <= 200ms، الاتصال ممتاز؛ وما فوقه يصنف كضعيف دون قطع.
  static const int healthyPingThresholdMs = 200;

  /// عدد الإخفاقات الشبكية المتتالية المطلوبة لإعلان فقدان الاتصال فعلياً.
  static const int maxConsecutiveFailures = 3;

  /// عدد النجاحات المتتالية المطلوبة لإعلان استعادة الاتصال واستقراره.
  static const int requiredConsecutiveSuccesses = 2;

  late final http.Client _client;
  Timer? _timer;
  bool _isMeasuring = false;
  bool _hasCompletedFirstMeasurement = false;
  int _consecutiveFailures = 0;
  int _consecutiveSuccesses = 0;

  /// **هل رأينا اتصالاً سليماً فعلًا؟**
  ///
  /// ويحكم **إعلان الفقدان** وحده: تطبيق يُقلع بلا شبكة ليس «فقد اتصالاً» —
  /// لم يكن متصلاً قط. وإعلانُه يُوهم اللاعب الكفيف بأن شيئاً انقطع ولم ينقطع،
  /// ويُشغّل نغمة لا يقابلها حدث.
  bool _wasOnline = false;

  /// **هل أُعلن الفقدان للاعب ولم يُعلن استعادته بعد؟**
  ///
  /// وهذا هو الفرق بين «انتقال الحالة» و«حدث يستحق الإعلان». كان الصوت
  /// يُشغَّل على انتقال `isOnline` وحده، و`ServerLatencyState.checking()` تحمل
  /// `isOnline = false` وهي **ليست** «غير متصل» بل «قيد التحقّق». فكان يقع
  /// انتقال `false→true` **بلا فقدان مُعلَن**:
  ///
  ///   أفتح التطبيق بلا شبكة ← أول قياس يفشل (بلا صوت، والحالة `offline` أي
  ///   `isOnline = false`) ← تعود الشبكة ← النجاح الأول ينشر `checking()`
  ///   ← النجاح الثاني ينشر `online` ⇒ انتقال `false→true` ⇒ **يُسمع «استعدت
  ///   الاتصال» ولم يُسمع «فقدت الاتصال» قط.**
  ///
  /// فصار الإعلان مربوطاً بـ**ما سُمع فعلًا** لا بشكل الحالة الداخلية: نغمة
  /// الاستعادة لا تُشغَّل إلا بعد فقدان سُمع، ونغمة الفقدان لا تُشغَّل إلا لمن
  /// رأى اتصالاً سليماً.
  bool _lossAnnounced = false;

  @override
  ServerLatencyState build() {
    _client = _customClient ?? http.Client();
    ref.onDispose(() {
      _timer?.cancel();
      _client.close();
    });
    Future<void>.microtask(() {
      // تحقق mounted بعد microtask لتجنب التشغيل بعد dispose
      if (!ref.mounted) return;
      _start();
    });
    return const ServerLatencyState.checking();
  }

  /// الفاصل التالي حسب حالة الاتصال الحالية (انظر الثوابت أعلاه).
  @visibleForTesting
  Duration nextRefreshDelay() {
    if (_consecutiveFailures == 0 && state.isOnline) {
      return healthyRefreshInterval;
    }
    if (!state.isOnline &&
        _consecutiveFailures >= fastRecoveryAttemptsBeforeBackoff) {
      return offlineBackoffInterval;
    }
    return recoveryRefreshInterval;
  }

  bool _stopped = false;

  void _start() {
    _stopped = false;
    _timer?.cancel();
    unawaited(_tick());
  }

  /// قياس ثم جدولة القياس التالي بمؤقّت منفرد (لا دوري) لأن الفاصل يتغيّر.
  Future<void> _tick() async {
    await measure();
    if (_stopped || !ref.mounted) return;
    _timer?.cancel();
    _timer = Timer(nextRefreshDelay(), () => unawaited(_tick()));
  }

  void pause() {
    _stopped = true;
    _timer?.cancel();
    _timer = null;
  }

  void resume() {
    if (_timer != null) return;
    _start();
  }

  /// يُستدعى عند عودة التطبيق للمقدمة. يصفّر عدّادات الفشل التي تراكمت أثناء
  /// غياب التطبيق، فلا يُعلن اللاعب عن «فقد اتصال» أو «استعادة» كاذبة بناءً
  /// على قياسات لم تحدث فعلاً في الخلفية.
  void resumeAndRecheck() {
    _consecutiveFailures = 0;
    _consecutiveSuccesses = 0;
    // نُبقي آخر حالة معلومة كما هي بدل إجبار الانتقال؛ القياس القادم يحسم.
    // (الفاصل الهادئ 60 ثانية، فلا ننتظره بعد العودة من الخلفية بل نقيس فوراً.)
    _start();
  }

  Uri? get _healthUri {
    final rawEndpoint = _tokenEndpoint.trim();
    if (rawEndpoint.isEmpty) {
      return null;
    }
    final endpoint = Uri.tryParse(rawEndpoint);
    if (endpoint == null ||
        !endpoint.hasScheme ||
        (endpoint.scheme != 'http' && endpoint.scheme != 'https') ||
        endpoint.host.isEmpty) {
      return null;
    }
    return endpoint.replace(path: '/health', query: null, fragment: null);
  }

  Future<void> measure() async {
    if (_isMeasuring) {
      return;
    }
    AppLifecycleState? lifecycle;
    try {
      lifecycle = WidgetsBinding.instance.lifecycleState;
    } catch (_) {}
    if (lifecycle == AppLifecycleState.paused ||
        lifecycle == AppLifecycleState.inactive ||
        lifecycle == AppLifecycleState.detached) {
      return;
    }
    final healthUri = _healthUri;
    if (healthUri == null) {
      _handleFailure();
      return;
    }

    _isMeasuring = true;
    final stopwatch = Stopwatch()..start();
    try {
      final response = await _client.get(healthUri).timeout(_requestTimeout);
      stopwatch.stop();
      if (!ref.mounted) return;
      if (response.statusCode == 200) {
        final elapsed = stopwatch.elapsedMilliseconds;
        _handleSuccess(elapsed);
      } else {
        _handleFailure();
      }
    } on TimeoutException {
      if (ref.mounted) _handleFailure();
    } on http.ClientException {
      if (ref.mounted) _handleFailure();
    } on FormatException {
      if (ref.mounted) _handleFailure();
    } on ArgumentError {
      if (ref.mounted) _handleFailure();
    } finally {
      _isMeasuring = false;
    }
  }

  void _handleSuccess(int latencyMs) {
    if (!ref.mounted) return;
    if (latencyMs <= healthyPingThresholdMs) {
      // بينغ ممتاز وسليم (أقل من أو يساوي 200ms)
      _consecutiveFailures = 0;
      _consecutiveSuccesses++;

      if (state.isOnline) {
        // متصل بالفعل ومستقر: نقوم فقط بتحديث زمن الاستجابة
        _publish(
          ServerLatencyState(
            isOnline: true,
            isChecking: false,
            latencyMs: latencyMs,
            isWeak: false,
          ),
        );
      } else {
        // كنا غير متصلين: نحتاج لنجاحين متتاليين للتأكد من الاستقرار
        // إلا في أول قياس بعد تشغيل التطبيق فيتصل مباشرة
        final canTransitionToOnline =
            !_hasCompletedFirstMeasurement ||
            _consecutiveSuccesses >= requiredConsecutiveSuccesses;
        if (canTransitionToOnline) {
          _publish(
            ServerLatencyState(
              isOnline: true,
              isChecking: false,
              latencyMs: latencyMs,
              isWeak: false,
            ),
          );
        } else {
          // نجاح أول بعد انقطاع، ما زال تحت التحقق لضمان الاستقرار
          _publish(const ServerLatencyState.checking());
        }
      }
    } else {
      // زمن الاستجابة تجاوز عتبة البينغ السليم (healthyPingThresholdMs = 200ms):
      // ضعف ملحوظ في الشبكة لكن الخادم استجاب بنجاح. لا نعلن انقطاعاً لأن
      // الخادم حي ومستجيب؛ نصنف الاتصال كضعيف دون قطع.
      _consecutiveFailures = 0;
      _consecutiveSuccesses++;

      if (state.isOnline) {
        _publish(
          ServerLatencyState(
            isOnline: true,
            isChecking: false,
            latencyMs: latencyMs,
            isWeak: true,
          ),
        );
      } else {
        final canTransitionToOnline =
            !_hasCompletedFirstMeasurement ||
            _consecutiveSuccesses >= requiredConsecutiveSuccesses;
        if (canTransitionToOnline) {
          _publish(
            ServerLatencyState(
              isOnline: true,
              isChecking: false,
              latencyMs: latencyMs,
              isWeak: true,
            ),
          );
        } else {
          _publish(const ServerLatencyState.checking());
        }
      }
    }
  }

  void _handleFailure() {
    if (!ref.mounted) return;
    _consecutiveFailures++;
    _consecutiveSuccesses = 0;

    if (_consecutiveFailures >= maxConsecutiveFailures) {
      _publish(const ServerLatencyState.offline());
    } else if (state.isOnline) {
      // فشل عابر مؤقت (مثل تأخر حزمة واحدة)، نبقي الاتصال متصلاً حتى لا يحدث تذبذب
      _publish(
        ServerLatencyState(
          isOnline: true,
          isChecking: false,
          latencyMs: state.latencyMs,
          isWeak: true,
        ),
      );
    } else {
      _publish(const ServerLatencyState.offline());
    }
  }

  void _publish(ServerLatencyState next) {
    if (!ref.mounted) return;
    state = next;
    if (next.isChecking) {
      // **«قيد التحقّق» ليست «غير متصل».** كانت `checking()` تحمل
      // `isOnline = false` فيُقرأ نشرُها انتقالاً إلى الانقطاع — وهي في الحقيقة
      // انتظار نجاح ثانٍ للتأكّد. فلا يُعلن منها شيء.
    } else if (next.isOnline) {
      final wasAnnouncedLost = _lossAnnounced;
      _wasOnline = true;
      _lossAnnounced = false;
      if (wasAnnouncedLost) {
        unawaited(
          ref.read(audioFeedbackProvider).play(AppSound.connectionRestored),
        );
      }
    } else {
      // **ولا يُعلن الفقدان إلا لمن رأى اتصالاً سليماً فعلًا.** تطبيق يُقلع بلا
      // شبكة ليس «فقد اتصالاً» — لم يكن متصلاً قط، وإعلانه يُوهم اللاعب بأن
      // شيئاً انقطع ولم ينقطع. ويُعلن مرة واحدة لكل انقطاع.
      if (_wasOnline && !_lossAnnounced) {
        _lossAnnounced = true;
        unawaited(
          ref.read(audioFeedbackProvider).play(AppSound.connectionLost),
        );
      }
      _wasOnline = false;
    }
    _hasCompletedFirstMeasurement = true;
  }
}
