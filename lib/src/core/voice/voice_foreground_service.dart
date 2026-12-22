import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../shared/models/app_settings.dart';

/// يبقي Android عملية التطبيق مرئية كنشاط صوتي فقط أثناء محادثة صوتية متصلة.
/// لا ينشئ محادثة من تلقاء نفسه ولا يعمل عند عدم وجود اتصال صوتي.
class VoiceForegroundService {
  /// خدمة FlutterForegroundTask مخصصة لبقاء المكالمة الصوتية نشطة — بنوع
  /// `microphone` **وحده**.
  ///
  /// **لماذا لا `mediaProjection`؟** لأن Agora تعلن خدمتها المستقلة
  /// `io.agora.rtc2.extensions.MediaProjectionMgr$LocalScreenSharingService`
  /// بنوع `mediaProjection` داخل حزمة `io.agora.rtc:full-screen-sharing`
  /// نفسها (مقروءة في `AndroidManifest.xml` الخاص بالحزمة)، وتُشغّلها هي عند
  /// `startScreenCapture`. فإعلانه على خدمتنا تصريحٌ زائد يفتح على التطبيق
  /// مراجعة «التقاط الشاشة» في Play بلا حاجة، وتمريره في `serviceTypes` كان
  /// يُطلق SecurityException على أندرويد ١٤+ لأن الخدمة لا تُشغَّل بالنوع
  /// نفسه في اللحظة نفسها.
  ///
  /// **ولماذا لا `dataSync`؟** لأن الخدمة لا تزامن بيانات أصلاً: مهمتها إبقاء
  /// المحادثة حيّة وبثّ نبضة كل ١٥ ثانية. وكل نوع معلن يجرّ معه تصريح
  /// `FOREGROUND_SERVICE_*` مقابل في Play Console، والأنواع المعلنة يجب أن
  /// تطابق المعلن في البيان حرفياً — وأي نوع يمرّره Dart ولا يجده أندرويد في
  /// `android:foregroundServiceType` يُسقط التطبيق بـSecurityException.
  static const List<ForegroundServiceTypes> _voiceServiceTypes =
      <ForegroundServiceTypes>[ForegroundServiceTypes.microphone];

  static Future<void> initialize([
    AppLanguage language = AppLanguage.arabic,
  ]) async {
    final copy = _copyFor(language);
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'gameplanet_voice_call',
        channelName: copy.channelName,
        channelDescription: copy.channelDescription,
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(15000),
        allowWakeLock: true, // wakeLock يُتحكم به عبر stop()
        allowWifiLock: true,
      ),
    );
  }

  /// يُشغّل الخدمة الأمامية، ويُرجع هل صارت عاملة فعلاً.
  static Future<bool> start({required AppLanguage language}) async {
    // Check POST_NOTIFICATIONS permission before starting foreground service (Android 13+)
    final notificationStatus = await Permission.notification.status;
    if (notificationStatus.isDenied || notificationStatus.isPermanentlyDenied) {
      final requested = await Permission.notification.request();
      if (!requested.isGranted) {
        // Cannot start foreground service without notification permission; caller should handle UI fallback
        return false;
      }
    }
    await initialize(language);
    final copy = _copyFor(language);
    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.updateService(
        notificationTitle: copy.notificationTitle,
        notificationText: copy.notificationText,
      );
      return true;
    }
    final result = await FlutterForegroundTask.startService(
      serviceId: 441,
      serviceTypes: _voiceServiceTypes,
      notificationTitle: copy.notificationTitle,
      notificationText: copy.notificationText,
      callback: _voiceForegroundCallback,
    );
    return result is ServiceRequestSuccess;
  }

  /// يضمن أن الخدمة الأمامية الأساسية للمحادثة تعمل أثناء مشاركة صوت الهاتف.
  ///
  /// لا يغيّر أنواع الخدمة: التقاط الشاشة تعلنه Agora في خدمتها المستقلة،
  /// وخدمتنا تبقى `microphone` وحدها. أُبقي النداء لأن المتحكّم الصوتي يعتمد
  /// نتيجته (`bool`) قبل `startScreenCapture` — والترتيب هو ما يمنع السقوط.
  static Future<bool> startPhoneAudioSharing({
    required AppLanguage language,
  }) {
    return start(language: language);
  }

  /// إبقاء الواجهة كما هي عند إيقاف مشاركة الصوت.
  ///
  /// لا حالة تُصفَّر: لم تعد الخدمة تحمل نوعاً خاصاً بمشاركة الصوت، فإيقاف
  /// الالتقاط لا يستلزم إعادة تشغيلها.
  static Future<void> stopPhoneAudioSharing() async {}

  static Future<void> stop() async {
    await FlutterForegroundTask.stopService();
  }

  static _VoiceNotificationCopy _copyFor(
    AppLanguage language,
  ) => switch (language) {
    AppLanguage.arabic => const _VoiceNotificationCopy(
      channelName: 'محادثة GamePlanet الصوتية',
      channelDescription: 'يظهر أثناء استمرار محادثة صوتية نشطة.',
      notificationTitle: 'GamePlanet — محادثة صوتية نشطة',
      notificationText: 'يمكنك التحدث والاستماع أثناء استخدام تطبيقات أخرى.',
    ),
    AppLanguage.english => const _VoiceNotificationCopy(
      channelName: 'GamePlanet voice chat',
      channelDescription: 'Shown while a voice conversation is active.',
      notificationTitle: 'GamePlanet — Voice chat active',
      notificationText: 'You can talk and listen while using other apps.',
    ),
    AppLanguage.french => const _VoiceNotificationCopy(
      channelName: 'Chat vocal GamePlanet',
      channelDescription: 'Affiché pendant une conversation vocale active.',
      notificationTitle: 'GamePlanet — Chat vocal actif',
      notificationText:
          'Vous pouvez parler et écouter en utilisant d’autres applications.',
    ),
    AppLanguage.spanish => const _VoiceNotificationCopy(
      channelName: 'Chat de voz de GamePlanet',
      channelDescription: 'Se muestra durante una conversación de voz activa.',
      notificationTitle: 'GamePlanet — Chat de voz activo',
      notificationText:
          'Puedes hablar y escuchar mientras usas otras aplicaciones.',
    ),
  };
}

class _VoiceNotificationCopy {
  const _VoiceNotificationCopy({
    required this.channelName,
    required this.channelDescription,
    required this.notificationTitle,
    required this.notificationText,
  });

  final String channelName;
  final String channelDescription;
  final String notificationTitle;
  final String notificationText;
}

@pragma('vm:entry-point')
void _voiceForegroundCallback() {
  FlutterForegroundTask.setTaskHandler(_VoiceForegroundTaskHandler());
}

class _VoiceForegroundTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {
    FlutterForegroundTask.sendDataToMain(const {'type': 'voiceHeartbeat'});
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}

  @override
  void onReceiveData(Object data) {}

  @override
  void onNotificationButtonPressed(String id) {}

  @override
  void onNotificationPressed() {}

  @override
  void onNotificationDismissed() {}
}
