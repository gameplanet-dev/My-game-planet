import 'package:flutter_riverpod/flutter_riverpod.dart';

/// يحتفظ بإشارة مؤقتة لجلسة مستعادة فقط. لا تُضبط هذه الإشارة أثناء
/// تسجيل الدخول الأول أو إكمال الملف الشخصي، لذلك لا تسمع تلك التدفقات صوتاً.
final startupWelcomeAudioProvider =
    NotifierProvider<StartupWelcomeAudioController, bool>(
      StartupWelcomeAudioController.new,
    );

class StartupWelcomeAudioController extends Notifier<bool> {
  @override
  bool build() => false;

  void queueForRestoredSession() => state = true;

  bool takeQueuedWelcome() {
    if (!state) {
      return false;
    }
    state = false;
    return true;
  }
}
